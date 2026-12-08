{ ... }:

{
  imports = [
    ./hardware.nix
    
    ../modules/base
    ../modules/desktop/niri
    ../modules/desktop/rofi
    ../modules/apps
    ../modules/ai/opencode.nix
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
