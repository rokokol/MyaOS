import { readFileSync } from "node:fs";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.registerMcpServer("mcp-thing", {
    url: "@url@",
    headers: { Authorization: `Bearer ${readFileSync("@tokenFile@", "utf8").trim()}` },
    description:
      "Read and update shared tasks, private notes, direct messages, skills, and shared files",
    exposure: "deferred",
    toolExposure: { read_direct: "direct" },
  });
}
