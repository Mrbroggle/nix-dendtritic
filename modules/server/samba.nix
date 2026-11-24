{config, ...}: let
  inherit (config.homelab) ipaDomain ipaRealm mediaRoot;
in {
  flake.nixosModules.samba = {
    pkgs,
    config,
    lib,
    ...
  }: {
    boot.supportedFilesystems = ["zfs"];
    boot.zfs.extraPools = ["allison_cameron" "gregory_house"];

    security.krb5 = {
      enable = true;
      settings = {
        libdefaults = {
          default_realm = ipaRealm;
          dns_lookup_realm = false;
          dns_lookup_kdc = true;
          rdns = false;
          ticket_lifetime = "24h";
          forwardable = true;
        };
        realms.${ipaRealm} = {
          kdc = "ipa.${ipaDomain}:88";
          master_kdc = "ipa.${ipaDomain}:88";
          admin_server = "ipa.${ipaDomain}:749";
          default_domain = ipaDomain;
          pkinit_anchors = "FILE:/etc/ipa/ca.crt";
        };
        domain_realm = {
          ".${ipaDomain}" = ipaRealm;
          "${ipaDomain}" = ipaRealm;
        };
      };
    };

    # SSSD for FreeIPA user/group resolution, SSH keys, and sudo
    services.sssd = {
      enable = true;
      config = ''
        [sssd]
        services = nss, pam, ssh, sudo
        domains = ${ipaDomain}

        [domain/${ipaDomain}]
        id_provider = ipa
        auth_provider = ipa
        access_provider = ipa
        chpass_provider = ipa
        sudo_provider = ipa
        ipa_domain = ${ipaDomain}
        ipa_server = ipa.${ipaDomain}
        ipa_hostname = nix-server.${ipaDomain}
        krb5_store_password_if_offline = True
        cache_credentials = True
        ipa_server_mode = False
      '';
    };

    system.nssDatabases.sudoers = lib.mkAfter ["sss"];

    security.pam.services = {
      sshd.makeHomeDir = true;
      login.makeHomeDir = true;
    };

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = true;
        KerberosAuthentication = true;
        GSSAPIAuthentication = true;
      };
      authorizedKeysCommand = "${pkgs.sssd}/bin/sss_ssh_authorizedkeys";
      authorizedKeysCommandUser = "nobody";
    };

    services.samba = {
      enable = true;
      openFirewall = false;
      settings = {
        global = {
          "workgroup" = lib.head (lib.splitString "." ipaRealm);
          "realm" = ipaRealm;
          "server string" = "NAS Server";
          "netbios name" = "NAS-SERVER";

          "security" = "user";
          "kerberos method" = "dedicated keytab";
          "dedicated keytab file" = "/etc/krb5.keytab";
          "pam password change" = "yes";
          "obey pam restrictions" = "yes";

          "hosts allow" = "10.1. 127.0.0.1 localhost";
          "hosts deny" = "0.0.0.0/0";
          "server min protocol" = "SMB2";

          "vfs objects" = "catia fruit streams_xattr";
          "fruit:metadata" = "stream";
          "fruit:model" = "MacSamba";
        };

        media = {
          path = mediaRoot;
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "@media";
          "force group" = "media";
          "create mask" = "0664";
          "directory mask" = "0775";
        };
      };
    };

    services.samba-wsdd = {
      enable = true;
      openFirewall = false;
    };
  };
}
