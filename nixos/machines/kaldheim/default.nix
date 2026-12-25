{
  imports = [
    ./configuration.nix
    ./hardware-configuration.nix
    ../../common
    ../../common/amd-gpu.nix
    ../../common/geoclue.nix
    ../../common/workstation
    ../../common/workstation/battmon.nix
  ];
}
