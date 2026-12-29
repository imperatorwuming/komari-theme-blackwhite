const server = require("server");
const fs = require("fs");
const path = require("path");
const { readAdminPrincipal } = require("./src/model.js");
const storageDir = __storageDir__;
const statePath = path.join(storageDir, "state.json");
function isMissingFile(error, file) {
  if (typeof error?.code === "string") return error.code === "ENOENT";
  // Goja exposes a Go PathError. MoeJS statSync reports only its message.
  // Confirm either form through accessSync, which supplies a Node error code.
  const operations = ["lstat", "stat", "open"];
  const pathError = error?.value;
  const missingCandidate = pathError
    ? pathError.Path === file && operations.includes(pathError.Op)
    : operations.some(op => error?.message === `${op} ${file}: no such file or directory`);
  if (!missingCandidate) return false;
  try {
    fs.accessSync(file);
  } catch (probeError) {
    return probeError?.code === "ENOENT";
  }
  return false;
}

function readState() {
  return credentialState.read();
}
const credentialState = require("./src/json-state.js").jsonState(
  statePath, isMissingFile, () => ({ nodes: {} }), (s) => {
    if (!s || typeof s.nodes !== "object" || !s.nodes)
      throw new Error("探测器凭证状态格式无效");
    return { nodes: s.nodes };
  },
);
function writeState(state) {
  credentialState.write({ nodes: state.nodes });
}
function respond(res, status, body) {
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.end(JSON.stringify(body));
}
function authorized(req, res) {
  if (readAdminPrincipal(req.context?.principal)) return true;
  respond(res, req.context?.principal?.type === "anonymous" ? 401 : 403, {
    error: "管理员身份必需",
  });
  return false;
}
function readBody(req) {
  const workerResult = /^\/api\/blackwhite-network-observatory\/v2\/workers\/(?:node|probe)\/[^/]+\/result(?:\?|$)/.test(String(req.url || ""));
  if (!req.body || req.body.length > (workerResult ? 1000000 : 131072))
    throw new Error(workerResult ? "结果请求为空或超过 1 MB" : "请求内容为空或超过 128 KiB");
  return JSON.parse(req.body);
}
function load() {
  const worker = require("./src/native-controller.js").registerNativeController(
    {
      server,
      storageDir,
      isMissingFile,
      respond,
      authorized,
      readBody,
      readState,
      writeState,
      provisionPingCatalog: true,
    },
  );
  server.cron("* * * * *", () => {
    void worker.tick();
    worker.measurements.refresh(worker.read());
  });
}
