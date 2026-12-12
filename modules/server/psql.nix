{
  flake.nixosModules.psql = {
    pkgs,
    lib,
    ...
  }: {
    services = {
      postgresql = {
        enable = true;
        enableTCPIP = true;
        settings = {
          listen_addresses = lib.mkForce "127.0.0.1";
          shared_buffers = "1GB";
          effective_cache_size = "3GB";
          work_mem = "16MB";
        };
        ensureDatabases = [
          "authentik"
          "synapse"
          "steam_header"
          "steam_test"
        ];
        ensureUsers = [
          {
            name = "authentik";
            ensureDBOwnership = true;
          }
          {
            name = "synapse";
            ensureDBOwnership = true;
          }
          {
            name = "steam_header";
            ensureDBOwnership = true;
          }
        ];
        authentication = pkgs.lib.mkOverride 10 ''
          local all all trust
          host  all all 127.0.0.1/32 scram-sha-256
          host  all all ::1/128      scram-sha-256
        '';
      };

      postgresqlBackup = {
        enable = true;
        location = "/var/backup/postgresql";
        databases = ["authentik" "matrix-synapse"];
        startAt = "03:30:00";
      };

      pgadmin = {
        enable = false;
        initialEmail = "gradyb@gradyb.info";
        initialPasswordFile = pkgs.writeText "pgadmin-pass" "test";
      };
    };
  };
}
