# Obsidian look configuration (no vault notes or plugin binaries).
{ config, lib, ... }:

let
  obsidianDir = "${config.home.homeDirectory}/Documents/Obsidian-Vault/.obsidian";

  # Files Obsidian or the Noctalia template rewrite are seeded once so they
  # stay writable afterwards.
  seedOnce =
    rel: source:
    let
      target = "${obsidianDir}/${rel}";
    in
    ''
      if [[ ! -e ${lib.escapeShellArg target} ]]; then
        run mkdir -p ${lib.escapeShellArg (builtins.dirOf target)}
        run cp ${lib.escapeShellArg (toString source)} ${lib.escapeShellArg target}
        run chmod u+w ${lib.escapeShellArg target}
      fi
    '';
in
{
  # Static look files nothing rewrites. Noctalia owns snippets/noctalia.css.
  home.file = {
    "Documents/Obsidian-Vault/.obsidian/snippets/graph-colors.css".source =
      ./obsidian/assets/snippets/graph-colors.css;
    "Documents/Obsidian-Vault/.obsidian/themes/Rose Pine".source = ./obsidian/assets/themes/rose-pine;
    "Documents/Obsidian-Vault/.obsidian/themes/Tokyo Night".source =
      ./obsidian/assets/themes/tokyo-night;
  };

  home.activation.seedObsidianLook = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatStrings [
      (seedOnce "app.json" ./obsidian/assets/app.json)
      (seedOnce "appearance.json" ./obsidian/assets/appearance.json)
      (seedOnce "graph.json" ./obsidian/assets/graph.json)
    ]
  );
}
