{ pkgs, ... }:

let
  python = pkgs.python3.withPackages (ps: [ ps.dbus-next ]);
in
{
  programs.firefox = {
    enable = true;
    package = pkgs.firefox.override {
      # Allow this administrator-owned AutoConfig to call Firefox's Quit API.
      # This is the AutoConfig sandbox, not the web-content sandbox.
      extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
    };
    # Restore normally after Quit, without relying on crash recovery.
    policies.Preferences."browser.startup.page" = {
      Value = 3;
      Status = "default";
    };
    autoConfig = builtins.readFile ./config/shutdown.js;
  };

  # logind announces shutdown before stopping the desktop. Allow our delay
  # inhibitor enough time to finish Firefox's normal Quit sequence.
  services.logind.settings.Login.InhibitDelayMaxSec = 30;

  home-manager.users.andres.systemd.user.services.firefox-shutdown = {
    Unit = {
      Description = "Save Firefox sessions before shutdown";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${python}/bin/python ${./config/shutdown.py}";
      Restart = "on-failure";
      RestartSec = 3;
      RuntimeDirectory = "firefox-shutdown";
      RuntimeDirectoryMode = "0700";
      UMask = "0077";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
