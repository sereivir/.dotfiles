{ pkgs, ... }:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  networking.networkmanager.enable = true;

  programs.git.enable = true;
  programs.firefox.enable = true;
  programs.yazi.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  environment.systemPackages = with pkgs; [
    alacritty
    curl
    wget
    unzip
    ripgrep
    fd
    vscode
    fastfetch
  ];
}
