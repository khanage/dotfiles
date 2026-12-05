_: {
  flake.nixosModules.steam = {pkgs, ...}: {
    programs = {
      gamemode.enable = true;
      gamescope.enable = true;
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        protontricks.enable = true;
        extraPackages = with pkgs; [gamemode freetype];
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
        package = pkgs.steam.override {
          extraEnv = {
            STEAM_COMPAT_MOUNTS = "/games";
          };
        };
      };
    };
  };
}
