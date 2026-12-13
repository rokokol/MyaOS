{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs) kicad;
in
{
  options.rokokol.kicad.enable = lib.mkEnableOption "KiCad with its project review MCP server" // {
    default = config.rokokol.workstation.enable;
  };

  config = lib.mkIf config.rokokol.kicad.enable {
    home.packages = [ kicad ];

    programs.mcp.servers.kicad = {
      command = lib.getExe pkgs.kicad-mcp-pro;
      args = [
        "--transport"
        "stdio"
        "--profile"
        "review"
        "--mode"
        "readonly"
        "--no-telemetry"
        "--project-dir"
        "."
      ];
      env = {
        KICAD_MCP_HEADLESS = "true";
        KICAD_MCP_KICAD_CLI = "${kicad}/bin/kicad-cli";
        KICAD_MCP_WORKSPACE_ROOT = ".";
      };
    };
    rokokol.agents.mcpGroups.kicad = "creative";
  };
}
