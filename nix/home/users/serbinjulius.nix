{ config, pkgs, ... }:
{
  home.stateVersion = "26.05";

  imports = [
    ../modules/sway.nix
    ../modules/alacritty.nix
    ../modules/qutebrowser.nix
    ../modules/emacs.nix
    ../modules/zsh.nix
    ../modules/starship.nix
    ../modules/hledger.nix
    ../modules/timew.nix
  ];

  home.packages = with pkgs; [
    git
    curl
    wget
    tree
    unzip
    zip
    tmux
    htop
    aria2
    wl-clipboard
    bluetui
    freecad
    zathura
    musescore
    webcord
  ];

  home.file.".ssh/config".source = ../../../configs/ssh/config;
}
