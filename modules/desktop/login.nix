{ ... }:

{
  # Select the UWSM-managed Hyprland session at login.
  services.displayManager.regreet.enable = true;
  services.displayManager.regreet.cageArgs = [ "-s" "-d" "-m" "last" ];
}
