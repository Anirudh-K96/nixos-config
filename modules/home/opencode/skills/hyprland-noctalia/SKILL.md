---
name: hyprland-noctalia
description: Configure Hyprland and Noctalia on NixOS by inspecting the user's config repo, checking Hyprland version/syntax against the wiki, and preserving the declarative Noctalia setup.
---

## When to use

Use when changing Hyprland compositor settings, keybinds, window rules, or Noctalia shell configuration on the user's NixOS system.

## Workflow

1. **Inspect the user's config repo first.** Before suggesting changes, find how Hyprland and Noctalia are actually configured: Home Manager modules, the Lua config (home/hyprland/hyprland.lua, loaded by Home Manager) or Noctalia's declarative settings (home/noctalia.nix). Follow the existing pattern rather than inventing a new one. If the repo is not in the current workspace, ask the user where it is.

2. **Verify Hyprland version and syntax.** Hyprland configuration syntax and keywords change between versions. Determine the user's installed Hyprland version (from the flake lock, NixOS/Home Manager package, or by asking if unclear), then check the `hyprland-wiki` reference before suggesting config keywords or options. Do not rely on memory alone. Note: hyprlang / hyprland.conf syntax is deprecated; use the hl.* API from the wiki and never write hyprlang syntax.

3. **Respect the declarative Noctalia setup.** Noctalia is configured declaratively through Home Manager (`programs.noctalia.settings` in home/noctalia.nix). The GUI writes its own settings file at `~/.local/state/noctalia/settings.toml`, which loads after the declarative config and overrides it. If a declared value seems ignored, check that file first. Follow whatever declarative method the repo already uses instead of hand-editing a runtime file that the GUI would overwrite.

4. **Make minimal changes consistent with the repo**, ask before editing files, and summarize what changed and why.

5. **Cite the reference docs you used.** In your response, name the references consulted (for example `hyprland-wiki` and `noctalia-shell`) and, where relevant, the specific pages/paths or the user's local config files.

## Guardrails

- Never guess Hyprland keywords or option names; verify against the wiki and installed version first.
- Do not break or bypass the repo's existing declarative configuration method.
- Never run denied commands (`nixos-rebuild build --flake .#<host>`, `nix-collect-garbage`, `nix-env`, `rm -rf`, `git push --force`).