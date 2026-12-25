# Zed editor configuration.
{ ... }:

{
  programs.zed-editor = {
    enable = true;
    # Package is already installed in packages.nix.
    package = null;

    # Keep settings.json writable so Zed and the activation merge can update it.
    mutableUserSettings = true;

    extensions = [
      "catppuccin-blur"
      "catppuccin-icons"
      "html"
      "jetbrains-new-ui-icons"
      "lua"
      "material-icon-theme"
      "nix"
      "nvim-nightfox"
      "tokyo-night"
    ];

    userSettings = {
      cli_default_open_behavior = "existing_window";
      project_panel.dock = "left";
      outline_panel.dock = "left";
      collaboration_panel.dock = "left";
      git_panel.dock = "left";
      icon_theme = "JetBrains New UI Icons (Dark)";
      agent = {
        dock = "right";
        inline_assistant_model = {
          provider = "copilot_chat";
          model = "oswe-vscode-prime";
        };
        default_model = {
          provider = "ollama";
          model = "qwen3:8b";
        };
        model_parameters = [ ];
      };
      features.edit_prediction_provider = "copilot";
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      vim_mode = true;
      ui_font_size = 16;
      buffer_font_size = 15;
      theme = {
        mode = "dark";
        light = "Rosé Pine Dawn";
        dark = "Catppuccin Espresso (Blur)";
      };
      languages.Nix.language_servers = [
        "nixd"
        "!nil"
      ];
      nixd.nixpkgs.expr = "import <nixpkgs> {}";
    };
  };
}
