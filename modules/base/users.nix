{ ... }:

{
  users.users.andres = {
    isNormalUser = true;
    description = "Andres";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = [ ];
  };
}
