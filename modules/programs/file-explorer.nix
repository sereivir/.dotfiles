{ pkgs, ... }:

{
  # GIO backends, including Nautilus Trash.
  services.gvfs.enable = true;
  home-manager.users.andres.home.packages = [ pkgs.nautilus ];
}
