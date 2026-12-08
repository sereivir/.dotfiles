{ ... }:

{
  programs.niri.enable = true;

  home-manager.users.andres =
    { config, ... }:
    {
      # Link to the file in this repo instead of copying it into /nix/store.
      # Niri live-reloads the config on save, so edits apply without a rebuild
      # as long as you edit this file (not the symlink target directly).
      xdg.configFile."niri/config.kdl".source =
        config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/.dotfiles/modules/desktop/niri/config.kdl";
    };
}
