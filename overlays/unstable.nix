{
  inputs,
  nixpkgsConfig,
  system,
  ...
}:
_final: _prev: {
  unstable = import inputs.nixpkgs-unstable {
    inherit system;
    config = nixpkgsConfig;
  };
}
