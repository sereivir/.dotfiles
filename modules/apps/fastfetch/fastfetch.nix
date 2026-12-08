{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.fastfetch ];

  home-manager.users.andres =
    { config, ... }:
    {
      xdg.configFile."fastfetch/config.jsonc".source =
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/.dotfiles/modules/apps/fastfetch/config.jsonc";
    };
}
