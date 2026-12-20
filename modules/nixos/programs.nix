# Shell and runtime program configuration.
{ ... }:

{
  # --- AppImage ---
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # --- nix-ld ---
  programs.nix-ld.enable = true;

  # --- Shell ---
  programs.fish.enable = true;

  # --- Screen recording ---
  programs.gpu-screen-recorder.enable = true;
}
