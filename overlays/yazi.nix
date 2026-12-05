{ inputs, ... }:
# See WORKAROUNDS.md for the source pin and the Russian key map
_final: prev:
let
  inherit (inputs) yazi-source;
  date = builtins.substring 0 8 yazi-source.lastModifiedDate;
  inherit (builtins.fromTOML (builtins.readFile "${yazi-source}/Cargo.toml")) workspace;
  upstream = prev.callPackage "${yazi-source}/nix/yazi-unwrapped.nix" {
    inherit date;
    rev = yazi-source.shortRev;
    version = "${workspace.package.version}-unstable-${date}-${yazi-source.shortRev}";
  };
in
{
  yazi-unwrapped = upstream.overrideAttrs (previous: {
    # The upstream build selects LLD, which the Nix compiler wrapper cannot find
    buildPhase = null;
    patches = (previous.patches or [ ]) ++ [
      ../patches/yazi-langmap.patch
      ../patches/yazi-chord-tables.patch
    ];
    postInstall = previous.postInstall + ''
      installShellCompletion --cmd yazi --nushell ./assets/completions/yazi.nu
      installShellCompletion --cmd ya --nushell ./assets/completions/ya.nu
    '';
    requiredSystemFeatures = (previous.requiredSystemFeatures or [ ]) ++ [ "big-parallel" ];
  });
  yaziPlugins = prev.yaziPlugins // {
    compress = prev.yaziPlugins.compress.overrideAttrs {
      version = "0.6-unstable-${inputs.compress-yazi.lastModifiedDate}";
      src = inputs.compress-yazi;
    };
    relative-motions = prev.yaziPlugins.relative-motions.overrideAttrs (previous: {
      patches = (previous.patches or [ ]) ++ [ ../patches/relative-motions-ya-emit.patch ];
    });
  };
}
