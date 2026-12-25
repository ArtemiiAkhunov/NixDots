{ pkgs, ... }:
let
  userList = {
    MadamOfTheLags = "52ab5996-386b-3ffc-a686-ac6b4a7fd802";
    MewodyChan = "e9361905-58f1-34d6-b545-728c6c6b3324";
    RyugaMaster = "97bce91d-d35f-31e4-a54b-81948f4d158c";
    Liushu = "c150778b-e9f1-3c4b-ae29-1c24dffc1fb4";
    ProfTrench = "9f55640f-c2c1-3289-b707-c1ac3250e6d5";
    Reiiine = "e232bca4-2dd5-315d-b281-1f24f9277d8d";
    Littledreamystar = "d6f1120b-404f-3482-b1ed-d39c9592a60d";
  };
  # Real Mojang account UUIDs (required for online-mode = true). ProfTrench
  # omitted: no current Mojang account matches that username.
  onlineUserList = {
    MadamOfTheLags = "f9f91bbf-5755-4de6-8828-0c54ab2bbb53";
    MewodyChan = "fea8cb5f-cfdc-4949-a7f3-3b543e9fa97f";
    RyugaMaster = "4d934410-bc63-4d3c-b0e7-b756ff37021d";
    Liushu = "da8f5788-b464-465d-a45e-2543b5eb36e1";
    Reiiine = "ddad4ba1-92d9-4578-a994-1623e1cb3262";
    Littledreamystar = "1d3388ed-ea23-439a-96ef-33d49fe1c31f";
  };
  pookieList = {
    MadamOfTheLags = "f9f91bbf-5755-4de6-8828-0c54ab2bbb53";
    Stelo_Ligita = "c6828938-78bf-4eef-acf9-9caad2d2e07b";
  };
  modpack = builtins.fetchTarball {
    url = "https://github.com/LordOfTheLags/modpack/archive/refs/tags/v1.1.tar.gz";
    sha256 = "0ffpzw9gyxvxp74p9l1g3ls0r2fzkhm6k1sjcg4p47ylxyrfrj8r";
  };
  # COBBLEVERSE 1.8.1 (Modrinth version 3H4vNHWe): MC 1.21.1, Fabric 0.19.5
  pookieModpack =
    (pkgs.fetchModrinthModpack {
      url = "https://cdn.modrinth.com/data/Jkb29YJU/versions/3H4vNHWe/COBBLEVERSE%201.8.1.mrpack";
      packHash = "sha256-aOwBLrpLGOFI6Cfb4jrW8bru+ZTo9Or36Q7RVFiHx8U=";
      side = "server";
    }).addFiles
      {
        # The pack mislabels these as server-unsupported, but CobbleFurnies and
        # Rechiseled hard-depend on them, so the server refuses to start without them.
        "mods/athena-fabric-1.21.1-4.0.6.jar" = pkgs.fetchurl {
          url = "https://cdn.modrinth.com/data/b1ZV3DIJ/versions/JfyYsWKP/athena-fabric-1.21.1-4.0.6.jar";
          sha512 = "6fec9964e4ce654f3b0c7fd849e34ce28aaeed15557dc253bbef59c577add7b96fe2fb454ece6183aec8356bcfd8d9c7327f48ced154f48b75c78043dea7eb10";
        };
        "mods/fusion-1.3.16-fabric-mc1.21.jar" = pkgs.fetchurl {
          url = "https://cdn.modrinth.com/data/p19vrgc2/versions/LQSMRNBf/fusion-1.3.16-fabric-mc1.21.jar";
          sha512 = "0a4d2a195153cc41cd070908000283d1e6b3df2b5607605c965a7e80f3329270ad13593c2b1210fca0a6675ca9c0ef7adeb22535dfc2cfe16ffe48161b0358e9";
        };
      };
in
{
  networking.firewall.allowedUDPPorts = [ 24454 ]; # Simple Voice Chat

  services.minecraft-servers = {
    enable = true;
    eula = true;
    openFirewall = true;
    dataDir = "/data/minecraft/";

    servers = {

      dumDumServer = {
        enable = false;
        package = pkgs.neoforgeServers.neoforge-1_21_1.override { jre_headless = pkgs.jdk21_headless; };

        serverProperties = {
          gamemode = "survival";
          motd = "Yes, it's a minecraft server!";
          # dificulty = "something";
          simulation-distance = 15;
          white-list = true;
          online-mode = false;
        };

        whitelist = userList;
        jvmOpts = "-Xms8G -Xmx8G -XX:+UseG1GC -XX:MaxGCPauseMillis=50 -XX:+ParallelRefProcEnabled -XX:G1HeapRegionSize=16M";
      };

      moddedDumDumServer = {
        enable = false;
        package = pkgs.neoforgeServers.neoforge-1_21_1.override { jre_headless = pkgs.jdk21_headless; };

        operators = {
          MadamOfTheLags = {
            uuid = onlineUserList.MadamOfTheLags;
            level = 3;
            bypassesPlayerLimit = true;
          };
        };

        serverProperties = {
          gamemode = "survival";
          motd = "Yes, it's a minecraft server!";
          difficulty = "normal";
          simulation-distance = 15;
          max-players = builtins.length (builtins.attrNames onlineUserList);
          white-list = true;
          online-mode = true;
          allow-cheats = true;
          # Vanilla default (16) blocks all non-op players from breaking/placing
          # near world spawn; only MadamOfTheLags is opped, so everyone else was
          # locked out there. Disabled for a private friends server.
          spawn-protection = 0;
        };

        whitelist = onlineUserList;

        symlinks = {
          "mods" = "${modpack}/mods";
          "world/datapacks" = "${modpack}/datapacks";
        };

        files = {
          "config" = "${modpack}/config";
        };

        jvmOpts = "-Xms8G -Xmx8G -XX:+UseG1GC -XX:MaxGCPauseMillis=50 -XX:+ParallelRefProcEnabled -XX:G1HeapRegionSize=16M";
      };

      pookieland = {
        enable = true;
        package = pkgs.fabricServers.fabric-1_21_1.override {
          loaderVersion = "0.19.5";
          # Cobblemon pins Java 21 exactly. c2me's nested natives-math module wants 25
          # and is just skipped by the loader on 21.
          jre_headless = pkgs.jdk21_headless;
        };

        operators = {
          MadamOfTheLags = {
            uuid = pookieList.MadamOfTheLags;
            level = 3;
            bypassesPlayerLimit = true;
          };
        };

        serverProperties = {
          gamemode = "survival";
          motd = "Pookieland";
          difficulty = "normal";
          max-players = builtins.length (builtins.attrNames pookieList);
          white-list = true;
          online-mode = true;
          spawn-protection = 0;
          # Fresh world for COBBLEVERSE; the old Prominence world stays in ./world.
          level-name = "cobbleverse";
        };

        whitelist = pookieList;

        symlinks = {
          "mods" = "${pookieModpack}/mods";
        };

        files = {
          "config" = "${pookieModpack}/config";
          # Global Packs (config/global_packs.toml) loads ./datapacks server-wide.
          # Copied, not symlinked: MC 1.20+ rejects symlinked data packs.
          "datapacks" = "${pookieModpack}/datapacks";
        };

        jvmOpts = "-Xms8G -Xmx8G -XX:+UseG1GC -XX:MaxGCPauseMillis=50 -XX:+ParallelRefProcEnabled -XX:G1HeapRegionSize=16M";
      };
    };
  };
}
