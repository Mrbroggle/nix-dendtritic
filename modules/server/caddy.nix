{config, ...}: let
  inherit (config.homelab) domain serverLanIp;
in {
  flake.nixosModules.caddy = {
    pkgs,
    config,
    lib,
    ...
  }: {
    services.caddy = {
      enable = true;
      globalConfig = ''
        default_bind ${serverLanIp}
      '';

      virtualHosts = {
        "dash.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:8085
          '';
        };

        "auth.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:9000
          '';
        };

        "jellyfin.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:8096
          '';
        };

        "sonarr.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:8989
          '';
        };
        "radarr.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:7878
          '';
        };
        "prowlarr.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:9696
          '';
        };
        "bazarr.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:6767
          '';
        };
        "qbit.${domain}" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:8080
          '';
        };

        "matrix.${domain}" = {
          extraConfig = ''
            reverse_proxy /_matrix/* 127.0.0.1:8008
            reverse_proxy /_synapse/client/* 127.0.0.1:8008
          '';
        };

        "${domain}" = {
          extraConfig = ''
            handle /.well-known/matrix/server {
              header Content-Type application/json
              respond `{"m.server": "matrix.${domain}:443"}`
            }
            handle /.well-known/matrix/client {
              header Content-Type application/json
              header Access-Control-Allow-Origin *
              respond `{"m.homeserver": {"base_url": "https://matrix.${domain}"}}`
            }
          '';
        };

        "chat.${domain}" = {
          extraConfig = ''
            handle /config.json {
              root * /etc/element-web
              file_server
            }
            handle {
              root * ${pkgs.element-web}
              file_server
            }
          '';
        };

        "git.${domain}" = {
          extraConfig = ''
            @static path /cgit.css /cgit.png /favicon.ico /robots.txt
            handle @static {
              root * ${pkgs.cgit}/cgit
              file_server
            }
            handle {
              reverse_proxy unix//run/fcgiwrap-cgit.sock {
                transport fastcgi {
                  env SCRIPT_FILENAME ${pkgs.cgit}/cgit/cgit.cgi
                  env CGIT_CONFIG /etc/cgitrc
                }
              }
            }
          '';
        };
      };
    };
  };
}
