{ pkgs, ... }:

{
  # rofi-wayland was merged into rofi, which now includes Wayland support.
  environment.systemPackages = [ pkgs.rofi ];
}
