{ pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Hyprland supplies the portal backends.
  xdg.portal.config.hyprland = {
    default = [ "gtk" ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
    "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
    "org.freedesktop.impl.portal.GlobalShortcuts" = [ "hyprland" ];
    "org.freedesktop.impl.portal.InputCapture" = [ "hyprland" ];
  };

  security.polkit.enable = true;
  home-manager.users.andres = {
    xdg.configFile."hypr/hyprland.lua".source = ./hyprland/hyprland.lua;
    services.hyprpolkitagent.enable = true;

    # Portal idle inhibition only: no locking, suspend, or idle timers.
    services.hypridle = {
      enable = true;
      settings.general = {
        ignore_dbus_inhibit = false;
        inhibit_sleep = 0;
      };
    };

    home.packages = with pkgs; [
      brightnessctl
      dunst
      hyprlauncher
      hyprpaper
      playerctl
      wl-clipboard
    ];
  };
  environment.systemPackages = [ pkgs.fuzzel ];
}
