{ config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/ssh.nix
    ../../modules/docker.nix
    ../../modules/vpn.nix
    ../../modules/server/minecraft.nix
    ../../modules/server/homeassistant.nix
    ../../modules/server/calibre.nix
    ../../modules/server/incus.nix
  ];

  networking.hostName = "server";
  system.stateVersion = "26.05";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  users.users.serbinjulius = {
    isNormalUser = true;
    group = "serbinjulius";
    extraGroups = [ "wheel"];
  };
  users.groups.serbinjulius = {};

  time.timeZone = "Asia/Kolkata";

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    git
  ];

  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/6bce5b2b-f507-4b0a-9848-2a5feee4f3e5";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        security = "user";
	"map to guest" = "never";
      };
      data = {
        path = "/data";
	browseable = "yes";
	"read only" = "no";
	"valid users" = "serbinjulius";
	"force user" = "serbinjulius";
      };
    };
  };

  # nvidia drivers
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;

    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

    nvidiaSettings = true;

    open = false;
  };

  # sops
  sops.defaultSopsFile = ../../../secrets/server.yaml;
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
}
