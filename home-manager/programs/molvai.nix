{
  config,
  lib,
  pkgs,
  osConfig,
  inputs,
  ...
}:

# Keep speech recognition local. Only text post-processing needs the OpenRouter key from sops
{
  config = lib.mkIf config.rokokol.packages.pc {
    programs.molvai = {
      enable = true;
      guiPackage = inputs.molvai.packages.${pkgs.stdenv.hostPlatform.system}.molva-gui;

      settings = {
        llm = {
          enabled = true;
          provider = "openrouter";
          base_url = "https://openrouter.ai/api/v1";
          model = "z-ai/glm-5.3-flash";
          api_key_source = "env";
          api_key_env = "OPENROUTER_API_KEY";
          reasoning_effort = "low";
        };

        privacy.cloud_consent = true;
        gui.start_in_tray = true;
        mcp.enabled = true;

        # The text of a phrase is sealed in the journal; the key stays beside it with owner-only
        # permissions, and entries written before this line stay as they are
        journal.encrypt = true;

        hotkeys = {
          tap_toggles = true;
          push_to_talk = "Ctrl+Shift+Enter";
          toggle = "";
          command = "Shift+Alt+Enter";
          cancel = "Escape";
          style_next = "Super+Shift+M";
        };

        rules = {
          remove_repeats = false;
          remove_fillers = false;
          spoken_punctuation = false;
          structure = false;
        };
      };
    };

    programs.mcp.servers.molvai = {
      command = lib.getExe config.programs.molvai.package;
      args = [ "mcp" ];
    };

    rokokol.agents.mcpGroups.molvai = "huix";

    systemd.user.services.molva-daemon.Service.EnvironmentFile = [
      osConfig.sops.templates."molvai.env".path
    ];
  };
}
