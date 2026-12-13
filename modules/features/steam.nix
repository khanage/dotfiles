_: {
  flake.nixosModules.steam = {inputs, pkgs, ...}: let
    protonGe = inputs.proton-ge.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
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
          protonGe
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
