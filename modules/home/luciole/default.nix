# Luciole file chooser configuration.
# Noctalia owns colors.toml; settings.toml is seeded once so Luciole can
# keep rewriting its preferences.
{ config, lib, ... }:

let
  settingsFile = "${config.xdg.configHome}/luciole/settings.toml";
in
{
  home.activation.seedLucioleSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -e ${lib.escapeShellArg settingsFile} ]]; then
      run mkdir -p ${lib.escapeShellArg (builtins.dirOf settingsFile)}
      run cp ${lib.escapeShellArg (toString ./settings.toml)} ${lib.escapeShellArg settingsFile}
      run chmod u+w ${lib.escapeShellArg settingsFile}
    fi
  '';
}
