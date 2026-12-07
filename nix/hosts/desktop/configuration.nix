{ config, pkgs, ... }:
{

  imports = [
    ./hardware-configuration.nix 
    ../../modules/keyd.nix
    ../../modules/sway.nix
    ../../modules/fonts.nix
    ../../modules/bluetooth.nix
    ../../modules/vpn.nix
    ../../modules/ssh.nix
    ../../modules/tuigreet.nix
    ../../modules/steam.nix
  ];
  
  networking.hostName = "desktop";
  system.stateVersion = "26.05";

  boot.loader.systemd-boot.enable =true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  users.users.serbinjulius = {
    isNormalUser = true;
    group = "serbinjulius";
    extraGroups = [ "wheel" "video" "render" ];
    shell = pkgs.zsh;
  };
  users.groups.serbinjulius = {};

  time.timeZone = "Asia/Kolkata";

  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs;  [
    nh
  ];

  fileSystems."/data" = {
    device = "//192.168.0.2/data";
    fsType = "cifs";
    options = let
      automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";
    in [
      "credentials=/etc/nixos/smb-secrets"
      "uid=1000" "gid=100"
      automount_opts
    ];
  };

  stylix = {
    enable = true;
    enableReleaseChecks = false;
    image = ../../../configs/sway/wallpaper.jpg;
    polarity = "dark";
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sizes = {
        terminal = 11;
        applications = 11;
      };
    };
  };

  # graphics driver
  services.xserver.videoDrivers = [ "modesetting" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "i965";
  };

  hardware.cpu.intel.updateMicrocode = true;

}
