{
  config,
  lib,
  pkgs,
  osConfig,
  inputs,
  ...
}:

let
  package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.paper-search-mcp;
  envFile = osConfig.sops.templates."paper-search.env".path or null;
  env = lib.optionalAttrs (envFile != null) {
    PAPER_SEARCH_MCP_ENV_FILE = envFile;
  };
in
{
  options.rokokol.paper-search.enable = lib.mkEnableOption "paper search for this home's agents" // {
    default = config.rokokol.workstation.enable;
  };

  config = lib.mkIf (config.rokokol.paper-search.enable && osConfig.rokokol.paper-search.enable) {
    home.sessionVariables = env;

    programs.mcp.servers.paper-search = {
      command = lib.getExe package;
      inherit env;
    };

    rokokol.agents.mcpGroups.paper-search = "research";
  };
}
