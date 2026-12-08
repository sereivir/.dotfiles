{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.kitty ];

  home-manager.users.andres =
    { config, ... }:
    {
      xdg.configFile."kitty/kitty.conf".source =
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/.dotfiles/modules/desktop/kitty/config/kitty.conf";
    };
}
