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
      environmentFile = config.sops.secrets."server/authentik_env".path;
      settings = {
        disable_startup_analytics = true;
        avatars = "initials";
      };
      nginx.enable = false; # Prevent Authentik from enabling Nginx; Caddy handles proxying
    };
  };
}
