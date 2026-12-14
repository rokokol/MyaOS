{
  config,
  lib,
  osConfig,
  ...
}:

# Supply the secret file here because the shared flake cannot depend on the host secret store
{
  # The env file exists only where the system's rokokol.paper-search is on; without it the
  # server reaches every source anonymously
  options.rokokol.papers.enable = lib.mkEnableOption "the papers skill's tools" // {
    default = osConfig.rokokol.paper-search.enable;
    defaultText = lib.literalExpression "osConfig.rokokol.paper-search.enable";
  };

  config = lib.mkIf config.rokokol.papers.enable {
    programs.papers = {
      enable = true;
      envFile =
        if osConfig.rokokol.paper-search.enable then
          osConfig.sops.templates."paper-search.env".path
        else
          null;
      skills = {
        papers.enable = true;
        critical-thinking.enable = true;
      };
    };

    rokokol.agents = {
      skills = config.programs.papers.enabledSkills;
      skillGroups = lib.mapAttrs (_: _: "research") config.programs.papers.enabledSkills;
      mcpGroups = {
        paper-search = "research";
        zotero = "research";
      };
    };
  };
}
