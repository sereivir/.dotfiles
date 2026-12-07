{ pkgs, ... }:

{
  networking.networkmanager.enable = true;
  home-manager.users.andres.home.packages = [ pkgs.networkmanagerapplet ];
}
