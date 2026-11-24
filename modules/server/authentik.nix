{config, ...}: let
  inherit (config.homelab) domain;
in {
  flake.nixosModules.authentik = {
    pkgs,
    config,
    lib,
    ...
  }: {
    services.authentik = {
      enable = true;
      # File containing:
      #   AUTHENTIK_SECRET_KEY=<random-50-char-string>
      #   AUTHENTIK_POSTGRESQL__PASSWORD=<db-password>
      environmentFile = config.sops.secrets."server/authentik_env".path;
      settings = {
        email = {
          host = "localhost";
          port = 25;
          use_tls = false;
          use_ssl = false;
          from = "auth@${domain}";
        };
        disable_startup_analytics = true;
        avatars = "initials";
      };
      nginx.enable = false; # Prevent Authentik from enabling Nginx; Caddy handles proxying
    };
  };
}
