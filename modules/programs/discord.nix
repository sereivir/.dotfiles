{ pkgs, ... }:

{
  home-manager.users.andres.home.packages = [
    # Temporary workaround for the Discord updater (nixpkgs#596428).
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
