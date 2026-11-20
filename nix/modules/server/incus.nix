{ config, ... }:
{
  virtualisation.incus.enable = true;
  networking.nftables.enable = true;
  networking.firewall.trustedInterfaces = [ "incusbr0" ];
  users.users.serbinjulius.extraGroups = ["incus-admin" ];
}