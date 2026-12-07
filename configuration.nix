{ config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Machine and networking.
  networking.hostName = "mango";
  networking.networkmanager.enable = true;
  time.timeZone = "America/Bogota";

  # Local and keyboard.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # User.
  users.users."andres" = {
    isNormalUser = true;
    description = "Andres";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # Flakes and unfree packages.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;

  # System-wide applications and desktop plumbing.
  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
     vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
     wget
     git
     fastfetch
     opencode
     fuzzel
   ];

   programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
   };

   programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
    };

   # Use ReGreet to select the UWSM-managed Hyprland session at login.
   services.displayManager.regreet.enable = true;
   services.displayManager.regreet.cageArgs = [ "-s" "-d" "-m" "last" ];

   # Hyprland supplies the backends; explicitly select them per interface.
   xdg.portal.config.hyprland = {
    default = [ "gtk" ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
    "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
    "org.freedesktop.impl.portal.GlobalShortcuts" = [ "hyprland" ];
    "org.freedesktop.impl.portal.InputCapture" = [ "hyprland" ];
   };

   security.polkit.enable = true;

   # Graphics and audio for the AMD-based machine.
   hardware.graphics = {
   enable = true;
   enable32Bit = true;
   };   
   services.xserver.videoDrivers = [ "nvidia" ];
   hardware.nvidia.open = true;
   hardware.nvidia.modesetting.enable = true;

   services.pulseaudio.enable = false;
   services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
   };
   security.rtkit.enable = true;

   fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
  
   # User Folders
   home-manager.users.andres = {  
    xdg.userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = true; #change when hm upgrade
    }; 
  };

  #cachix
  nix.settings = {
    substituters = [ "https://hyprland.cachix.org" ];
    trusted-substituters = [ "https://hyprland.cachix.org" ];
    trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
    ];
  };

  # Keep this at the value from your existing installation.
  system.stateVersion = "26.11";
 
}
