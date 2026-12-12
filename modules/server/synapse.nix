{config, ...}: let
  inherit (config.homelab) domain;
in {
  flake.nixosModules.synapse = {
    pkgs,
    config,
    lib,
    ...
  }: {
    services.matrix-synapse = {
      enable = true;
      settings = {
        server_name = domain;
        signing_key_path = config.sops.secrets."server/synapse_signing_key".path;
        public_baseurl = "https://matrix.${domain}";
        enable_registration = false;
        max_upload_size = "100M";

        database = {
          name = "psycopg2";
          args = {
            user = "synapse";
            database = "synapse";
            host = "127.0.0.1";
            cp_min = 5;
            cp_max = 10;
          };
        };

        listeners = [
          {
            port = 8008;
            bind_addresses = ["127.0.0.1"];
            type = "http";
            tls = false;
            x_forwarded = true;
            resources = [
              {
                names = ["client" "federation"];
                compress = false;
              }
            ];
          }
        ];

        oidc_providers = [
          {
            idp_id = "authentik";
            idp_name = "Authentik SSO";
            issuer = "https://auth.${domain}/application/o/synapse/";
            client_id = "matrix-synapse";
            client_secret_path = "/run/secrets/server/synapse_oidc_secret";
            scopes = ["openid" "profile" "email"];
            user_mapping_provider.config = {
              localpart_template = "{{ user.preferred_username }}";
              display_name_template = "{{ user.name }}";
            };
          }
        ];
      };
      extraConfigFiles = [
        config.sops.secrets."server/synapse_secrets".path
      ];
    };
    environment.etc."element-web/config.json".text = builtins.toJSON {
      default_server_config."m.homeserver" = {
        base_url = "https://matrix.${domain}";
        server_name = domain;
      };
      brand = "Element";
      default_theme = "dark";
      show_labs_settings = true;
    };
  };
}
