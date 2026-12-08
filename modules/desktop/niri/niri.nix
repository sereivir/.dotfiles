{ config, pkgs, ... }:

{
  # System configuration
  programs.niri.enable = true;

  # Password-prompting login on tty1, followed by a Niri session.
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --user andres --cmd ${config.programs.niri.package}/bin/niri-session";
      user = "greeter";
    };
  };

  # Niri's NixOS module already enables portals, polkit, GNOME Keyring,
  # swaylock's PAM configuration, and the niri-session PATH fix.

  # Personal configuration
  home-manager.users.andres =
    { config, pkgs, ... }:
    {
      programs.fuzzel.enable = true;
      programs.swaylock.enable = true;
      programs.waybar = {
        enable = true;
        systemd.enable = true;
        systemd.target = "graphical-session.target";
      };
      services.mako.enable = true;
      services.swayidle = {
        enable = true;
        events = {
          before-sleep = "${pkgs.swaylock}/bin/swaylock -f";
          lock = "${pkgs.swaylock}/bin/swaylock -f";
        };
        timeouts = [
          {
            timeout = 600;
            command = "${pkgs.swaylock}/bin/swaylock -f";
          }
        ];
      };
      services.polkit-gnome.enable = true;

      home.packages = with pkgs; [
        swaybg
        xwayland-satellite
      ];

      xdg.configFile."niri/config.kdl".source =
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/.dotfiles/modules/desktop/niri/config.kdl";
    };

}
