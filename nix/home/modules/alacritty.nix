{ config, pkgs, ... }:
{
  programs.alacritty = {
    enable = true;
  };

  stylix.targets.alacritty.enable = true;
}