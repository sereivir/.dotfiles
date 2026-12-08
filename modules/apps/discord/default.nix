{ pkgs, ... }:

{
  # Niri is Wayland-only and does not run an X server. Electron apps such as
  # Discord would otherwise exit with "Missing X server or $DISPLAY". This
  # makes nixpkgs' Electron wrappers use Wayland natively.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = [
    # Backport of the official upstream fix (NixOS/nixpkgs#596428). Discord
    # 1.0.171 needs localModulesRoot in build_info.json to find its bundled
    # modules; without it it exits with "Cannot find module
    # 'discord_desktop_core'". nixos-unstable is still pinned before that fix,
    # so apply it here. Drop the override once `nix flake update` brings in
    # the fix.
    (pkgs.discord.override {
      unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          jq --arg root "$out/opt/Discord/modules" \
            '. + { disableUpdater: true, localModulesRoot: $root }' \
            "$out/opt/Discord/resources/build_info.json" > build_info.json
          install -m444 build_info.json "$out/opt/Discord/resources/build_info.json"
        '';
      });
    })
  ];
}
