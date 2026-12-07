{ pkgs, ... }:

{
  home-manager.users.andres = {
    home.packages = [ pkgs.noctalia ];

    # Version 5.6 reads base config here and writes GUI overrides separately
    # to ~/.local/state/noctalia/settings.toml. Keep that state writable.
    xdg.configFile."noctalia/settings.toml".source =
      ./noctalia/settings.toml;
  };
}
