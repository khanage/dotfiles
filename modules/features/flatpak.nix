{inputs, ...}: {
  flake.nixosModules.flatpak = _: {
    imports = [inputs.nix-flatpak.nixosModules.nix-flatpak];
    services.flatpak = {
      update.onActivation = true;
      uninstallUnmanaged = true;

      packages = [
        "com.bambulab.BambuStudio"
        "org.freecad.FreeCAD"
        "org.signal.Signal"
        "org.vinegarhq.Sober"
        "org.vinegarhq.Vinegar"
      ];
    };
  };
}
