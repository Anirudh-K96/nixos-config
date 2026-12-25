# Neovim (NvChad) configuration.
{ config, lib, ... }:

let
  nvimDir = "${config.xdg.configHome}/nvim";
in
{
  # Static NvChad files. Noctalia owns lua/matugen.lua and lua/plugins/base16.lua;
  # lazy.nvim owns lazy-lock.json, seeded once below so it stays writable.
  xdg.configFile = {
    "nvim/init.lua".source = ./config/init.lua;
    "nvim/lua/autocmds.lua".source = ./config/lua/autocmds.lua;
    "nvim/lua/chadrc.lua".source = ./config/lua/chadrc.lua;
    "nvim/lua/configs/conform.lua".source = ./config/lua/configs/conform.lua;
    "nvim/lua/configs/lazy.lua".source = ./config/lua/configs/lazy.lua;
    "nvim/lua/configs/lspconfig.lua".source = ./config/lua/configs/lspconfig.lua;
    "nvim/lua/mappings.lua".source = ./config/lua/mappings.lua;
    "nvim/lua/options.lua".source = ./config/lua/options.lua;
    "nvim/lua/plugins/init.lua".source = ./config/lua/plugins/init.lua;
  };

  home.activation.seedNvimLazyLock = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -e ${lib.escapeShellArg "${nvimDir}/lazy-lock.json"} ]]; then
      run mkdir -p ${lib.escapeShellArg nvimDir}
      run cp ${lib.escapeShellArg (toString ./config/lazy-lock.json)} ${lib.escapeShellArg "${nvimDir}/lazy-lock.json"}
      run chmod u+w ${lib.escapeShellArg "${nvimDir}/lazy-lock.json"}
    fi
  '';
}
