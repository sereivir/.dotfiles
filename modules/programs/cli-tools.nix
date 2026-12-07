{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [ vim wget git fastfetch ];
  home-manager.users.andres.home.packages = [ pkgs.git ];
}
