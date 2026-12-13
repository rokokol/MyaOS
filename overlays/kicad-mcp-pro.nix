{ inputs, ... }:
_final: prev:
let
  inherit (inputs) pyproject-build-systems pyproject-nix uv2nix;
  workspace = uv2nix.lib.workspace.loadWorkspace {
    workspaceRoot = inputs.kicad-mcp-pro.outPath;
  };
  pythonSet =
    (prev.callPackage pyproject-nix.build.packages {
      python = prev.python313;
    }).overrideScope
      (
        prev.lib.composeManyExtensions [
          pyproject-build-systems.overlays.wheel
          (workspace.mkPyprojectOverlay { sourcePreference = "wheel"; })
        ]
      );
in
{
  kicad-mcp-pro =
    (pythonSet.mkVirtualEnv "kicad-mcp-pro-env" workspace.deps.default).overrideAttrs
      (old: {
        meta = (old.meta or { }) // {
          description = "MCP server for KiCad project review";
          homepage = "https://github.com/oaslananka/kicad-mcp-pro";
          license = prev.lib.licenses.agpl3Only;
          mainProgram = "kicad-mcp-pro";
          platforms = prev.lib.platforms.linux;
        };
      });
}
