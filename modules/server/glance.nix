{config, ...}: let
  inherit (config.homelab) domain;
in {
  flake.nixosModules.glance = {
    pkgs,
    config,
    lib,
    ...
  }: {
    services.glance = {
      enable = true;
      settings = {
        server = {
          host = "127.0.0.1";
          port = 8085;
        };
        pages = [
          {
            name = "Homelab";
            columns = [
              {
                size = "small";
                widgets = [
                  {
                    type = "clock";
                    hour-format = "24h";
                  }
                  {
                    type = "server-stats";
                    servers = [
                      {
                        type = "local";
                        name = "Nix Server";
                      }
                    ];
                  }
                ];
              }
              {
                size = "full";
                widgets = [
                  {
                    type = "monitor";
                    cache = "1m";
                    title = "Core Infrastructure";
                    sites = [
                      {
                        title = "Authentik SSO";
                        url = "https://auth.${domain}";
                        icon = "si:authentik";
                      }
                      {
                        title = "FreeIPA";
                        url = "https://ipa.${domain}";
                        icon = "si:redhat";
                      }
                      {
                        title = "cgit";
                        url = "https://git.${domain}";
                        icon = "si:git";
                      }
                      {
                        title = "Element / Synapse";
                        url = "https://chat.${domain}";
                        icon = "si:matrix";
                      }
                    ];
                  }
                  {
                    type = "monitor";
                    cache = "1m";
                    title = "Media & Arrstack";
                    sites = [
                      {
                        title = "Jellyfin";
                        url = "https://jellyfin.${domain}";
                        icon = "si:jellyfin";
                      }
                      {
                        title = "Sonarr";
                        url = "https://sonarr.${domain}";
                        icon = "si:sonarr";
                      }
                      {
                        title = "Radarr";
                        url = "https://radarr.${domain}";
                        icon = "si:radarr";
                      }
                      {
                        title = "Prowlarr";
                        url = "https://prowlarr.${domain}";
                        icon = "si:prowlarr";
                      }
                      {
                        title = "Bazarr";
                        url = "https://bazarr.${domain}";
                        icon = "si:subtitles";
                      }
                      {
                        title = "qBittorrent";
                        url = "https://qbit.${domain}";
                        icon = "si:qbittorrent";
                      }
                    ];
                  }
                ];
              }
            ];
          }
        ];
      };
    };
  };
}
