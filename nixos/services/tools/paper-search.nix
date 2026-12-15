{
  config,
  lib,
  pkgs,
  inputs,
  rokokolName,
  ...
}:

{
  options.rokokol.paper-search.enable = lib.mkEnableOption "the paper-search-mcp system package" // {
    default = config.rokokol.workstation.enable;
  };

  config = lib.mkIf config.rokokol.paper-search.enable {
    environment.systemPackages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.paper-search-mcp
    ];

    # Only the workstation secret store supplies the address for Unpaywall
    sops = lib.mkIf config.rokokol.workstation.enable {
      secrets."unpaywall-email" = { };

      templates."paper-search.env" = {
        owner = rokokolName;
        content = ''
          PAPER_SEARCH_MCP_UNPAYWALL_EMAIL=${config.sops.placeholder."unpaywall-email"}
        '';
      };
    };
  };
}
