{
  flake.nixosModules.server = {
    pkgs,
    config,
    lib,
    ...
  }: let
    inherit (config.homelab) serverLanIp ipaContainerIp domain mediaRoot cgitReposRoot;
  in {
    flake.modules.nixos.server = {
      users.groups.media = {
        gid = 990;
      };

      networking = {
        hostName = "nix-server";
        domain = domain;
        useDHCP = false;
        interfaces.eth0.ipv4.addresses = [
          {
            address = serverLanIp;
            prefixLength = 24;
          }
          {
            address = ipaContainerIp;
            prefixLength = 24;
          }
        ];
        defaultGateway = "10.1.2.1";
        nameservers = [ipaContainerIp "1.1.1.1"];

        firewall = {
          enable = true;
          allowedTCPPorts = [
            22 # SSH
            80 # Caddy HTTP
            443 # Caddy HTTPS
            445 # Samba SMB
            139 # Samba NetBIOS
          ];
          allowedUDPPorts = [
            443 # Caddy HTTP/3 (QUIC)
            137 # Samba NetBIOS Name
            138 # Samba NetBIOS Datagram
            3702 # WS-Discovery (Windows network neighborhood)
            5353 # Avahi / mDNS
          ];
        };
      };

      # Ensure SOPS secrets are wired to your existing modules/secrets/secrets.yaml
      sops.secrets = {
        "server/authentik_env" = {}; # AUTHENTIK_SECRET_KEY=... & AUTHENTIK_POSTGRESQL__PASSWORD=...
        "server/synapse_secrets" = {
          # registration_shared_secret, macaroon_secret_key, form_secret
          owner = "matrix-synapse";
        };
        "server/postgres_synapse_pw" = {
          owner = "postgres";
        };
        "server/caddy_dns_token" = {}; # Optional: CLOUDFLARE_API_TOKEN=... for wildcard TLS
        "server/ipa_admin_pw" = {}; # FreeIPA Directory Manager / admin password
      };

      systemd.tmpfiles.rules = [
        "d ${mediaRoot} 0775 root media -"
        "d ${mediaRoot}/torrents 0775 root media -"
        "d ${mediaRoot}/torrents/movies 0775 root media -"
        "d ${mediaRoot}/torrents/tv 0775 root media -"
        "d ${mediaRoot}/torrents/music 0775 root media -"
        "d ${mediaRoot}/library 0775 root media -"
        "d ${mediaRoot}/library/movies 0775 root media -"
        "d ${mediaRoot}/library/tv 0775 root media -"
        "d ${mediaRoot}/library/music 0775 root media -"
        "d ${cgitReposRoot} 0755 git git -"
        "d /srv/ipa/data 0755 root root -"
      ];

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        publish = {
          enable = true;
          addresses = true;
          domain = true;
          userServices = true;
        };
      };
    };
    virtualisation.vmVariant = {
      # Allocate enough RAM/CPU for Postgres, Authentik, Synapse, and nspawn
      virtualisation = {
        memorySize = 8192; # 8 GB
        cores = 4;
        diskSize = 20480; # 20 GB ephemeral qcow2 disk
        graphics = false; # Run headless in your terminal (remove if you want a QEMU window)

        # Forward host laptop ports -> VM ports so you can test Caddy/services in your browser
        forwardPorts = [
          {
            from = "host";
            host.port = 8080;
            guest.port = 80;
          }
          {
            from = "host";
            host.port = 8443;
            guest.port = 443;
          }
          {
            from = "host";
            host.port = 2222;
            guest.port = 22;
          }
        ];
      };

      # Prevent the VM from hanging on missing bare-metal ZFS pools or physical NIC bridges
      boot.zfs.extraPools = lib.mkForce [];
      networking.bridges = lib.mkForce {};
      networking.useDHCP = lib.mkForce true;
    };
  };
}
