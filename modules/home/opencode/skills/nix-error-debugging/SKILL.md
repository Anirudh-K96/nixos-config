---
name: nix-error-debugging
description: Debug NixOS and Nix build or evaluation errors by reading full errors, using --show-trace and nix log, and checking renamed options with mcp-nixos.
---

## When to use

Use when a NixOS/Home Manager rebuild, `nix flake check`, `nix eval`, or Nix build fails.

## Workflow

1. **Read the FULL error first.** Do not rely only on the last line; inspect the complete error output to identify the failing option, module, derivation, or file.

2. **Get more trace detail.** Re-run the failing command with `--show-trace` (for example `nixos-rebuild build --flake .#<host> --show-trace`) to see the evaluation/stack trace.

3. **Inspect build logs.** For a failed derivation, find its store path in the error and run `nix log <drv-or-path>` to read the actual build failure.

4. **Check renamed or removed options.** For unknown/removed option errors, use the `mcp-nixos` tools to check the option on the user's nixpkgs release: use `nix` with `action: "info"` or `action: "search"`, `type: "option"`, and source `nixos` or `home-manager`. Confirm the current name, whether it moved, and whether it is still defined in the user's release. Never guess a replacement option name.

5. **Fix the root cause, then re-check.** Make the minimal fix and re-run `nix flake check` and `nixos-rebuild build --flake .#<host>` before suggesting the user switch.

## Guardrails

- **Never suggest `--impure` as a fix without asking the user first.** Explain why it might be needed and ask for confirmation.
- **Never suggest disabling checks** (such as skipping tests/checks or turning off verification) as a fix without asking the user first. Explain the tradeoff and ask.
- Do not guess option names or package names; verify with the `mcp-nixos` tools.
