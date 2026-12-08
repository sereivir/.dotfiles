{ ... }:

{
  programs.yazi.enable = true;

  home-manager.users.andres =
    { config, ... }:
    let
      configDirectory = "${config.home.homeDirectory}/.dotfiles/modules/desktop/yazi/config";
      link = config.lib.file.mkOutOfStoreSymlink;
    in
    {
      xdg.configFile = {
        "yazi/yazi.toml".source = link "${configDirectory}/yazi.toml";
        "yazi/theme.toml".source = link "${configDirectory}/theme.toml";
        "yazi/init.lua".source = link "${configDirectory}/init.lua";
        "yazi/keymap.toml".source = link "${configDirectory}/keymap.toml";
	"yazi/plugins/full-border.yazi".source =
          link "${configDirectory}/plugins/full-border.yazi";
      };
    };
}
