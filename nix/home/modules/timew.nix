{ config, pkgs, ... }:
{
  home.packages = [ pkgs.timewarrior ];

  home.sessionVariables = {
    TIMEWARRIORDB = "/data/system/state/timewarrior";
  };
}