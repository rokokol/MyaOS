{
  config,
  lib,
  inputs,
  ...
}:

let
  skills = lib.genAttrs [
    "security-best-practices"
    "security-threat-model"
  ] (name: "${inputs.openai-skills}/skills/.curated/${name}");
in
{
  rokokol.agents = {
    groups.reversing = "Reverse engineering tools and binary analysis";
    skills = lib.mkIf config.rokokol.workstation.enable skills;
    skillGroups = lib.mkIf config.rokokol.workstation.enable (lib.mapAttrs (_: _: "reversing") skills);
  };
}
