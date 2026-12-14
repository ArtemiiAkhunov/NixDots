{
  imports = [
    ./configuration.nix
    ./hardware-configuration.nix
    ../../common
    ../../common/amd-gpu.nix
    ../../common/rocm.nix
    ../../common/workstation
    ../../common/workstation/flatpak.nix
    ../../common/workstation/kdeconnect.nix
    ../../common/workstation/obs.nix
    ../../common/workstation/packages.nix
  ];
}
