#!/bin/sh
set -eu

project=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
archive=${1:-"$project/Blackwhite-Network-Observatory-latest.zip"}
test_dir=$(mktemp -d)
container=
plugin=blackwhite-network-observatory
observatory=/api/blackwhite-network-observatory/v2
cookie=/tmp/blackwhite-test-cookies
account='{"username":"blackwhite-test","password":"BlackwhiteFixture162"}'
image=ghcr.io/komari-monitor/komari:1.6.2@sha256:9f37fd4e55a6a38e7ef26f68fb389e207683e4544923c8b585f94b33d9ac6a0a

cleanup() {
  if [ -n "$container" ]; then docker rm -f "$container" >/dev/null 2>&1 || :; fi
  rm -rf "$test_dir"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

python3 - "$archive" "$test_dir/data/plugin/$plugin" <<'PY'
import sys
from zipfile import ZipFile

with ZipFile(sys.argv[1]) as package:
    package.extractall(sys.argv[2])
PY

# Keep ownership of the temporary data consistent on Linux and desktop Docker.
mkdir "$test_dir/cache"
container=$(docker run --detach --network none --user "$(id -u):$(id -g)" \
  --volume "$test_dir/data:/app/data" --volume "$test_dir/cache:/app/cache" "$image")

api() {
  endpoint=$1
  shift
  docker exec "$container" curl --fail-with-body --silent --show-error --max-time 10 \
    --header 'Content-Type: application/json' "$@" "http://127.0.0.1:25774$endpoint"
}

wait_for() {
  attempt=0
  while ! api "$@" >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 45 ] || [ "$(docker inspect --format '{{.State.Running}}' "$container")" != true ]; then
      echo "Komari 1.6.2 test endpoint unavailable: $1" >&2
      return 1
    fi
    sleep 1
  done
}

check_plugin_log() {
  api "/api/admin/plugin/logs?short=$plugin" --cookie "$cookie" | python3 -c '
import json, sys
logs = json.load(sys.stdin)["data"]["logs"]
assert "[plugin] loaded blackwhite-network-observatory" in logs, logs
assert "Blackwhite native scheduler:" not in logs, logs
assert "Blackwhite 默认 TCPing 配置:" not in logs, logs
'
}

wait_for_pings() {
  assigned=$1
  attempt=0
  until api /api/admin/ping/ --cookie "$cookie" | python3 -c '
import json, sys
tasks = json.load(sys.stdin)["data"]
assert len(tasks) == 186, len(tasks)
assert all(task["type"] == "tcp" and task["interval"] == 60 and not task["default_on"] for task in tasks)
assigned = {task["name"]: task["clients"] for task in tasks if task["clients"]}
assert assigned == ({name: [sys.argv[2]] for name in ("北京电信v4", "北京联通v4", "北京移动v4")} if sys.argv[1] == "yes" else {}), assigned
' "$assigned" "$node" 2>"$test_dir/ping-error"; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 45 ]; then
      cat "$test_dir/ping-error" >&2
      return 1
    fi
    sleep 1
  done
}

wait_for /api/install/status
api /api/install/complete --data '{"username":"blackwhite-test","password":"BlackwhiteFixture162","sitename":"Blackwhite test","metric_dsn":"file:/app/data/metrics.db"}' >/dev/null
wait_for /api/login --cookie-jar "$cookie" --data "$account"
node=$(api /api/admin/client/add --cookie "$cookie" --data '{"name":"Blackwhite fixture"}' |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["uuid"])')

test ! -e "$test_dir/data/plugin-data/$plugin/native-state.json"
api /api/admin/plugin/enabled --cookie "$cookie" --data '{"short":"blackwhite-network-observatory","enabled":true,"approved":true}' >/dev/null
api "$observatory/catalog" --cookie "$cookie" | python3 -c '
import json, sys
catalog = json.load(sys.stdin)
assert catalog.get("inventoryError") == "", catalog
'
check_plugin_log
test -s "$test_dir/data/plugin-data/$plugin/native-state.json"
wait_for_pings no

# Creating the first credential also reads a previously nonexistent state.json.
token=$(api "$observatory/nodes/$node/token" --cookie "$cookie" --data '{}' |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["token"])')
api "$observatory/workers/node/$node/verify" --header "Authorization: Bearer $token" --data '{}' >/dev/null
api "$observatory/workers/node/$node/default-performance" --header "Authorization: Bearer $token" \
  --data '{"weeklyHQ":true}' | python3 -c '
import json, sys
assert json.load(sys.stdin)["status"] == "enrolled"
'
api "$observatory/workers/node/$node/default-plans" --header "Authorization: Bearer $token" \
  --data '{"families":["4"],"provinces":["北京"],"speedFamilies":["4"],"runNow":true}' | python3 -c '
import json, sys
status = json.load(sys.stdin)
assert status["selectedProvinces"] == ["北京"] and len(status["provinces"]) == 31, status
assert len(status["jobs"]) == 4 and all(job["state"] == "queued" for job in status["jobs"]), status
'
wait_for_pings yes
api /api/blackwhite-network-observatory/v3/home-routes --cookie "$cookie" | python3 -c '
import json, sys
bindings = json.load(sys.stdin)["pingBindings"]
assert list(bindings.values()) == [[sys.argv[1]]] * 3, bindings
' "$node"

docker restart --time 5 "$container" >/dev/null
wait_for "$observatory/catalog" --cookie "$cookie"
api "$observatory/performance/settings" --cookie "$cookie" | python3 -c '
import json, sys
settings = json.load(sys.stdin)
config = settings["config"]
assert config["enabled"] and config["display"] and not config["publish"]
plan, = config["plans"]
assert plan["clients"] == [sys.argv[1]] and plan["scheduled"] and plan["enabled"]
assert plan["timing"]["rules"] == [dict(type="weekly", weekdays=[7], time="04:00", timezone="Asia/Shanghai")]
assert settings["nodes"][0]["nextAt"] > 0
' "$node"
api "$observatory/workers/node/$node/verify" --header "Authorization: Bearer $token" --data '{}' >/dev/null
wait_for_pings yes
check_plugin_log

echo "Komari 1.6.2: empty storage, credential creation, weekly HQ, catalogue and restart passed."
