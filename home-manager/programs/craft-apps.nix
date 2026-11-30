{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.rokokol.craft-apps.enable = lib.mkEnableOption "the Craft Apps suite" // {
    default = config.rokokol.workstation.enable;
  };

  config = lib.mkIf config.rokokol.craft-apps.enable {
    home.packages = with pkgs.unstable; [
      cadcraft
      deckcraft
      filmcraft
      gridcraft
      lightcraft
      pdfcraft
      photocraft
      soundcraft
      vectorcraft
      wordcraft
    ];

    xdg.mimeApps.defaultApplications =
      let
        wordcraft = "ai.storyteller.wordcraft.desktop";
        gridcraft = "ai.storyteller.gridcraft.desktop";
        deckcraft = "ai.storyteller.deckcraft.desktop";
      in
      {
        "application/msword" = wordcraft;
        "application/rtf" = wordcraft;
        "application/vnd.oasis.opendocument.text" = wordcraft;
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = wordcraft;
        "application/vnd.openxmlformats-officedocument.wordprocessingml.template" = wordcraft;

        "application/vnd.oasis.opendocument.spreadsheet" = gridcraft;
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = gridcraft;

        "application/vnd.openxmlformats-officedocument.presentationml.presentation" = deckcraft;
        "application/vnd.openxmlformats-officedocument.presentationml.slideshow" = deckcraft;
        "application/vnd.openxmlformats-officedocument.presentationml.template" = deckcraft;

        "image/vnd.adobe.photoshop" = "ai.storyteller.photocraft.desktop";
      };
  };
}
