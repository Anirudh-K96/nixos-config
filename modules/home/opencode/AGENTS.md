# Global instructions

## Style
- Keep answers short and to the point.
- If I'm wrong or my plan is bad, say so and explain why. Don't just agree.
- I'm an EEE student, so state units and assumptions in electronics answers.

## System
- NixOS (flakes), Hyprland, Noctalia shell. Find the hostname with `hostname`.
- My NixOS config is a git repo. If you don't know where it is, check
  `readlink -f /etc/nixos`, otherwise ask me once.

## NixOS rules
- Never run `nixos-rebuild switch|boot|test`. Build only
  (`nixos-rebuild build --flake .#<host>`), show me the summary, and I run the
  switch myself.
- Never run `nix flake update`, `nix-collect-garbage`, or `nix-env`. Ask first.
- No global installs (npm -g, pip, cargo install). Use `nix shell`, `nix run`,
  or the project's devShell.
- Before writing any NixOS or Home Manager option, verify it exists with the
  mcp-nixos tools. Don't guess option or package names.
- `git add` new files before building (flakes ignore untracked files).
- Make minimal diffs. Don't reformat or reorganize files I didn't ask about.
- Don't edit `hardware-configuration.nix` or any secrets (sops/agenix) files.
- Hyprland and Noctalia config is version-sensitive. Check the installed
  version and the referenced docs before suggesting keywords or options.

## Hobby / electronics projects
- Use a per-project `flake.nix` devShell or `shell.nix`. Don't install tools
  globally.
- Never guess pinouts, voltages, or component values. Check the datasheet or
  tell me you're unsure.

## Safety
- Ask before deleting files or running anything destructive.
- Never print or commit API keys, passwords, or tokens.
