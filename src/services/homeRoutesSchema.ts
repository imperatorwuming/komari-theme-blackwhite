import { z } from "zod";
import { diagnosticNodesSchema } from "./homeDiagnostics";
const evidence = z.object({
  label: z.string().max(512),
  displayLabel: z.string().max(100).optional(),
  networkLabels: z.array(z.string().max(100)).max(64).optional(),
  pathKind: z.enum(["single", "combined", "varied", "unknown"]).optional(),
  asns: z.array(z.string()).max(64),
  at: z.string().datetime(),
  reportId: z.string().default(""),
  diagnostic: z.string().default(""),
  samples: z.number().int().nonnegative(),
  confirmed: z.number().int().nonnegative().optional(),
  observed: z.number().int().nonnegative().optional(),
  variants: z.number().int().nonnegative().optional(),
  observations: z.array(z.unknown()).max(12).default([]),
  state: z.enum(["ok", "partial", "missing", "stale"]),
});
const row = z.object({
  carrier: z.enum(["电信", "联通", "移动"]),
  forward: evidence.nullable(),
  return: evidence.nullable(),
});
export const homeRoutesSchema = z.object({
  available: z.boolean(),
  configuredFamilies: z.record(z.string(), z.array(z.enum(["4", "6"]))).optional(),
  quickCheck: z.boolean().default(false),
  quickFamilies: z.record(z.string(), z.array(z.enum(["4", "6"]))).default({}),
  access: z.enum(["admin", "public"]).default("public"),
  published: z.array(z.string()).default([]),
  pingBindings: z.record(z.string(), z.array(z.string())).optional(),
  defaultPlanNodes: z.array(z.string()).optional(),
  display: z.boolean().default(true),
  labelMode: z.enum(["preferred", "full"]).default("preferred"),
  showDetails: z.boolean().default(false),
  backfillPending: z.boolean().default(false),
  performance: z.object({nodes:z.array(z.string()),expanded:z.boolean()}).optional().catch(undefined),
  ipCapabilityExpanded: z.boolean().optional(),
  diagnostics: diagnosticNodesSchema.optional().catch(undefined),
  nodes: z.record(
    z.string(), z.object({ "4": z.array(row).max(3), "6": z.array(row).max(3) }),
  ),
});
export type RouteEvidence = z.infer<typeof evidence>;
export type HomeRoutes = z.infer<typeof homeRoutesSchema>;
