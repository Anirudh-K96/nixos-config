# Starship prompt configuration.
{ ... }:

{
  # --- Starship ---
  programs.starship = {
    enable = true;
    enableFishIntegration = true;

    settings = {
      format = ''
        [╭╴](fg:arrow)$username$os$git_branch(at $directory)$fill $cmd_duration $time($python$conda$nodejs$c$rust$java)
        [╰─](fg:arrow)$character
      '';

      add_newline = true;
      palette = "normal";
      palettes.normal = {
        arrow = "#b58fff";
        os = "#b58fff";
        os_admin = "#ff6f9b";
        directory = "#b58fff";
        time = "#c79aff";
        git = "#4c3a70";
        git_status = "#c79aff";
        node = "#a8e6cf";
        python = "#d8b4ff";
        conda = "#89c3b3"; # pine darkened a little
        java = "#ff6f9b";
        rust = "#e0c1ff";
        clang = "#4c3a70";
        duration = "#ff6f9b";
        text_color = "#e8d8ff";
        text_light = "#000000";
      };

      username = {
        style_user = "bold os";
        style_root = "bold os_admin";
        format = "[󱄅  $user](fg:$style) ";
        disabled = false;
        show_always = true;
      };

      os = {
        format = "on [($name)]($style) ";
        style = "bold blue";
        disabled = true;
        symbols = {
          Alpine = " ";
          Arch = "󱄅 "; # replaced
          Debian = " ";
          EndeavourOS = " ";
          Fedora = " ";
          Linux = " ";
          Macos = " ";
          Manjaro = " ";
          Mint = " ";
          NixOS = "󱄅 ";
          openSUSE = " ";
          Pop = " ";
          SUSE = " ";
          Ubuntu = " ";
          Windows = " ";
        };
      };

      character = {
        success_symbol = "[󰍟](fg:arrow)";
        error_symbol = "[󰍟](fg:red)";
      };

      directory = {
        format = "[$path](bold $style)[$read_only]($read_only_style) ";
        truncation_length = 2;
        style = "fg:directory";
        read_only_style = "fg:directory";
        before_repo_root_style = "fg:directory";
        truncation_symbol = "…/";
        truncate_to_repo = true;
        read_only = "  ";
      };

      time = {
        disabled = false;
        format = "[󱑈 $time]($style) ";
        time_format = "%H:%M";
        style = "bold fg:time";
      };

      cmd_duration = {
        disabled = false;
        format = "took [ $duration]($style) ";
        style = "bold fg:duration";
        min_time = 500;
      };

      git_branch = {
        format = "via [$symbol$branch]($style) ";
        style = "bold fg:git";
        symbol = " ";
      };

      git_status = {
        format = "[ $all_status$ahead_behind ]($style)";
        style = "fg:text_color bg:git";
        disabled = true;
      };

      docker_context = {
        disabled = false;
        symbol = " ";
      };

      package = {
        disabled = false;
      };

      fill = {
        symbol = " ";
      };

      nodejs = {
        format = "[ $symbol$version ]($style)";
        style = "bg:node fg:text_light";
        symbol = " ";
        version_format = "$raw";
        disabled = false;
      };

      python = {
        disabled = false;
        format = "[ $symbol$pyenv_prefix($version)( \\($virtualenv\\)) ]($style)";
        symbol = " ";
        version_format = "$raw";
        style = "bg:python fg:text_light";
      };

      conda = {
        format = "[ $symbol$environment ]($style)";
        style = "bg:conda fg:text_light";
        ignore_base = false;
        disabled = false;
        symbol = " ";
      };

      java = {
        format = "[ $symbol$version ]($style)";
        style = "bg:java fg:text_light";
        version_format = "$raw";
        symbol = " ";
        disabled = false;
      };

      c = {
        format = "[ $symbol($version(-$name)) ]($style)";
        style = "bg:clang fg:text_light";
        symbol = " ";
        version_format = "$raw";
        disabled = false;
      };

      rust = {
        format = "[ $symbol$version ]($style)";
        style = "bg:rust fg:text_light";
        symbol = " ";
        version_format = "$raw";
        disabled = false;
      };
    };
  };
}
