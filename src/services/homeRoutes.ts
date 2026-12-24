import { fetchWithTimeout } from "@/utils/abort";
import type { HomeRoutes } from "./homeRoutesSchema";
export type { HomeRoutes, RouteEvidence } from "./homeRoutesSchema";

export async function getHomeRoutes(
  { signal }: { signal: AbortSignal },
  admin = false,
): Promise<HomeRoutes> {
  const response = await fetchWithTimeout(
    "/api/blackwhite-network-observatory/v3/" +
      (admin ? "home-routes" : "public/routes"),
    { credentials: "same-origin" },
    10_000,
    signal,
  );
  // Theme remains usable without the optional plugin or on an older plugin.
  const body: unknown = response.ok ? await response.json().catch(() => null) : null;
  if ([404, 401, 403].includes(response.status) ||
      (response.ok && body === null && response.headers.get("content-type")?.includes("text/html")))
    return {
      available: false,
      quickCheck: false, quickFamilies: {},
      nodes: {},
      access: admin ? "admin" : "public",
      published: [],
      display: true,
      labelMode: "preferred", showDetails: false, backfillPending: false,
    };
  if (!response.ok) throw new Error("线路摘要暂不可用");
  // Keep optional diagnostics out of the initial bundle on sites without the plugin.
  const { homeRoutesSchema } = await import("./homeRoutesSchema");
  const parsed = homeRoutesSchema.safeParse(body);
  if (!parsed.success) {
    throw new Error("线路摘要格式不兼容，请更新网络观测插件");
  }
  return parsed.data;
}
