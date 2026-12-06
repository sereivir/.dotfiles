{ config, pkgs, ... }:

{
  home.username = "andres";
  home.homeDirectory = "/home/andres";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
  services.hyprpolkitagent.enable = true;

  # Provide org.freedesktop.ScreenSaver for GTK portal idle inhibition.
  # Do not add idle timers, locking, or suspend actions.
  services.hypridle = {
    enable = true;
    settings.general = {
      ignore_dbus_inhibit = false;
      inhibit_sleep = 0;
    };
  };

  # User applications.
  home.packages = with pkgs; [
    brightnessctl
    # Temporary workaround for the Discord updater (nixpkgs#596428).
    (discord.override {
      unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          jq --arg root "$out/opt/Discord/modules" \
            '. + { disableUpdater: true, localModulesRoot: $root }' \
            "$out/opt/Discord/resources/build_info.json" > build_info.json
          install -m444 build_info.json "$out/opt/Discord/resources/build_info.json"
        '';
      });
    })
    git
    kitty
    dunst
    hyprlauncher
    hyprpaper
    nautilus
    networkmanagerapplet
    playerctl
    spotify
    noctalia
    wl-clipboard
    vscode
  ];

}
