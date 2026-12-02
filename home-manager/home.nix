{ inputs, lib, config, pkgs, ... } :

{
  # You can import other home-manager modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/home-manager):
    # inputs.self.homeManagerModules.example

    # Or modules exported from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModules.default

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    ./zsh
    ./hyprland
  ];

  home.sessionPath = [ "$HOME/.local/bin" ];
  xdg = {
      enable = true;
      configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/os-config/dotfiles/dot-config/nvim";
      configFile.herdr.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/os-config/dotfiles/dot-config/herdr";
      configFile.foot.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/os-config/dotfiles/dot-config/foot";
      configFile.tofi.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/os-config/dotfiles/dot-config/tofi";
  };


  home.packages = with pkgs; [
    # xdg-utils
    wl-clipboard
    fastfetch
    tree-sitter
    ripgrep
    unzip
    mihomo
    foot
    hyprlauncher
    htop
    uv
    nix-output-monitor
    imv


    unstablePkgs.claude-code
    unstablePkgs.zotero
    tofi
    # pkgs-unstable.claude-code

  ];

  # Required when this file is also evaluated standalone via the
  # `home-manager` CLI. The NixOS module defaults these to the same values, so
  # both deployment paths agree.
  home.username = "elzh";
  home.homeDirectory = "/home/elzh";

  home.stateVersion = "26.05";
}
