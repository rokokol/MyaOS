{
  config,
  lib,
  pkgs,
  osConfig,
  inputs,
  ...
}:
let
  cfg = config.programs.pi-coding-agent;
  url = "http://ru-msk-1.rudd-company.ts.net:10000";
  mcpUrl = "${url}/mcp";
  tokenFile = osConfig.sops.secrets."mcp-thing-pi-token".path;
  json = pkgs.formats.json { };
in
{
  options.rokokol.mcp-thing.enable = lib.mkEnableOption "the MCP Thing workspace client" // {
    default = false;
  };

  config = lib.mkIf (config.rokokol.mcp-thing.enable && config.rokokol.pi.enable) {
    programs.pi-coding-agent.settings.extensions = [
      "${cfg.configDir}/extensions/mcp-thing.ts"
      "${inputs.mcp-thing}/adapters/pi/extension.ts"
    ];

    rokokol.agents.skills.team-coordination = "${inputs.mcp-thing}/skills/team-coordination";

    home.file = {
      "${cfg.configDir}/extensions/mcp-thing.ts".source = pkgs.replaceVars ./mcp-thing-client.ts {
        inherit mcpUrl tokenFile;
      };
      "${cfg.configDir}/mcp-thing.json".source = json.generate "pi-mcp-thing.json" {
        inherit url tokenFile;
      };
    };
  };
}
