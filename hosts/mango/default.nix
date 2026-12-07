{ ... }:

{
  imports = [
    ./hardware.nix

    ../../modules/base
    ../../modules/hardware/nvidia-gpu.nix
    ../../modules/hardware/pipewire.nix
    ../../modules/network/networkmanager.nix

    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/noctalia.nix
    ../../modules/desktop/login.nix
    ../../modules/desktop/fonts.nix

    ../../modules/programs/cli-tools.nix
    ../../modules/programs/discord.nix
    ../../modules/programs/file-explorer.nix
    ../../modules/programs/firefox.nix
    ../../modules/programs/kitty.nix
    ../../modules/programs/nvim.nix
    ../../modules/programs/obsidian.nix
    ../../modules/programs/spotify.nix
    ../../modules/programs/steam.nix
    ../../modules/programs/vscode.nix
    ../../modules/ai/opencode.nix
    ../../modules/programs/ffxiv.nix
  ];

  networking.hostName = "mango";
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  time.timeZone = "America/Bogota";

  # Compatibility versions from this installation, not package versions.
  system.stateVersion = "26.11";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    users.andres = {
      home.username = "andres";
      home.homeDirectory = "/home/andres";
      home.stateVersion = "26.11";
    };
  };
}
