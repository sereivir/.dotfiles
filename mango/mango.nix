{ pkgs, ... }:

{
  imports = [
    ./hardware.nix
    
    ../modules/desktop/niri/niri.nix
    ../modules/desktop/rofi/rofi.nix
    ../modules/apps/discord.nix
    ../modules/apps/spotify.nix
    ../modules/apps/steam.nix
    ../modules/desktop/kitty/kitty.nix
    ../modules/apps/firefox/firefox.nix
    ../modules/desktop/fastfetch/fastfetch.nix
    ../modules/desktop/yazi/yazi.nix
    ../modules/ai/opencode/opencode.nix
  ];

  # Foundation: Nix, networking, editors, and everyday tools.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  networking.networkmanager.enable = true;

  programs.git.enable = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  environment.systemPackages = with pkgs; [
    curl
    wget
    unzip
    ripgrep
    fd
    vscode
  ];

  networking.hostName = "mango";
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  time.timeZone = "America/Bogota";

  
  i18n.defaultLocale = "en_US.UTF-8";
  users.users.andres = {
    isNormalUser = true;
    description = "Andres";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  
  nixpkgs.config.allowUnfree = true;
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;
  hardware.nvidia.modesetting.enable = true;


  
  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  # Keep the latest five generations of each profile, including the system.
  nix.gc.options = "--delete-older-than +5";

  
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
