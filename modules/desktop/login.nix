{ lib, pkgs, ... }:

{
  # Text-only login; keep Hyprland managed by UWSM after authentication.
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session = {
      user = "greeter";
      command = lib.escapeShellArgs [
        "${pkgs.tuigreet}/bin/tuigreet"
        "--time"
        "--remember"
        "--width"
        "50"
        "--greeting"
        "Welcome to mango"
        "--cmd"
        "${pkgs.uwsm}/bin/uwsm start hyprland.desktop"
      ];
    };
  };
}
