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
