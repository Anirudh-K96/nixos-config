---
name: nixos-safe-rebuild
description: Safely change NixOS/Home Manager configuration by verifying options with mcp-nixos, checking the flake, and building without switching.
---

## When to use

Use when changing the user's NixOS or Home Manager configuration (options, packages, services, modules).

## Workflow

1. **Verify options before writing them.** Use the `mcp-nixos` MCP tools (`nix` and `nix_versions`) to confirm every NixOS/Home Manager option you plan to add or change exists for the user's nixpkgs release. Check the option name, type, and current definition with `action: "info"`, `type: "option"`, and the appropriate source (`nixos` or `home-manager`). If an option may have moved or been renamed, search with `action: "search"` and verify against the user's nixpkgs version. Do not guess option names.

2. **Make the edit only after verification.** Editing files requires asking the user first. Keep changes minimal and consistent with the existing config style.

3. **Stage new files.** Flakes ignore untracked files, so run `git add` for every new file you created (or tell the user to stage it if staging is not allowed).

4. **Check the flake.** Run `nix flake check`.

5. **Build without switching.** Ask the user for the target host if it is not known, then run `nixos-rebuild build --flake .#<host>`.

6. **Show the system diff.** Run `nix store diff-closures /run/current-system ./result` and summarize what changed.

7. **Summarize the changes** clearly for the user.

8. **NEVER run `nixos-rebuild switch`, `boot`, or `test`.** The user must run `sudo nixos-rebuild switch --flake .#<host>` themselves after reviewing the build.

## Guardrails

- Never run `nix-collect-garbage`, `nix-env`, `rm -rf`, or `git push --force`; they are denied.
- Do not bypass verification or checks.
