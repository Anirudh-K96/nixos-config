# NixOS config repo (/etc/nixos)

## Layout
- Flake, host `voidinator`. Hosts: hosts/voidinator/. NixOS modules: modules/nixos/.
  Home Manager (username in flake.nix): modules/home/.
- Hyprland (Lua) config: modules/home/hyprland/hyprland.lua, loaded by Home Manager.
  There is no /etc/hypr and no HYPRLAND_CONFIG variable.

## Workflow after any change
1. `git add -A` (new files), then `nix flake check` and
   `nixos-rebuild build --flake .#voidinator`; show
   `nix store diff-closures /run/current-system ./result`.
2. If the build passes, commit locally with a short imperative message
   (e.g. "hyprland: add screen shader"). One logical change per commit.
3. Tell me to run `rebuild` (and relog or reboot if needed). Do NOT push yet.
4. When I reply that it works, run `git push`.
   If I say it broke, fix it and commit again. Do not push the broken state.

## Git rules
- Plain `git` only, never `sudo git`. Never force-push or rewrite pushed history.
- Before each commit check `git diff --cached --stat` and scan for secrets
  (tokens, passwords, keys). Never commit service.json, auth.json or .env files.
- Only commit/push in this repo.
