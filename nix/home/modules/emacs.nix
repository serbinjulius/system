{ config, pkgs, ... }:
{
  programs.emacs = {
    enable = true;

    extraPackages = epkgs: [
      epkgs.vterm
      epkgs.magit
    ];
  };

  xdg.configFile."emacs/init.el".source = ../../../configs/emacs/init.el;
}
