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

  # NOTE: flake.nix 中设置了 home-manager.useGlobalPkgs = true，
  # home-manager 会直接复用系统级 nixpkgs，此模块不能再设置 nixpkgs.*（否则报
  # "`nixpkgs` options are disabled when `home-manager.useGlobalPkgs` is enabled"）。
  # 所需的 overlays 与 allowUnfree 已在 nixos/configuration.nix 中全局配置。

  home.sessionPath = [ "$HOME/.local/bin" ];
  xdg = {
      enable = true;
      configFile.nvim.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dot-config/nvim";
      configFile.herdr.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dot-config/herdr";
      configFile.foot.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dot-config/foot";
  };


  home.packages = with pkgs; [
    fastfetch
    wl-clipboard
    tree-sitter
    ripgrep
    unzip
    mihomo
    foot
    hyprlauncher
    htop
    uv
    unstablePkgs.claude-code
    # pkgs-unstable.claude-code
  ];

  home.stateVersion = "26.05";
}
