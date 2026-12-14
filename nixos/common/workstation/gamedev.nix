{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    godot # obviously
    aseprite # PixelArt Maybe LibreSprite if no money
    sfxr # Audio effects
    lmms # Music
    blender # 3D if feeling audacious
  ];
}
