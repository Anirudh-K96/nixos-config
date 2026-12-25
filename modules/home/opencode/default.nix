# OpenCode configuration.
{ ... }:

{
  programs.opencode = {
    enable = true;
    # Package is already installed in NixOS (opencode-desktop).
    package = null;

    # Declarative settings live in home-manager.json while OpenCode keeps its
    # own opencode.jsonc, service.json and auth files writable and unmanaged.
    mutableSettings = true;

    # Non-secret settings only; local opencode.jsonc keeps the context7
    # Authorization header and the generated provider model list.
    settings = builtins.fromJSON (builtins.readFile ./settings.json);

    context = ./AGENTS.md;
    skills = ./skills;
  };
}
