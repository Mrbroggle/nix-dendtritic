{
  flake.nixosModules.jellyfin = {pkgs, ...}: {
    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        libva-vdpau-driver
        libvdpau-va-gl
      ];
    };

    services.jellyfin = {
      enable = true;
      group = "media";
      openFirewall = false;
    };
    users.users.jellyfin.extraGroups = ["video" "render" "media"];
  };

  flake.nixosModules.arr = {
    services.sonarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };

    services.radarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };

    services.prowlarr = {
      enable = true;
      openFirewall = false;
    };

    services.bazarr = {
      enable = true;
      group = "media";
      openFirewall = false;
    };

    # Download client (qBittorrent headless)
    services.qbittorrent = {
      enable = true;
      group = "media";
      webuiPort = 8080;
      openFirewall = false;
    };
  };
}
