{config, ...}: let
  inherit (config.homelab) ipaContainerIp domain;
in {
  flake.nixosModules.ipa = {
    pkgs,
    config,
    lib,
    ...
  }: {
    virtualisation.oci-containers = {
      backend = "podman";
      containers.freeipa = {
        image = "quay.io/freeipa/freeipa-server:fedora-41";
        hostname = "ipa.${domain}";
        volumes = [
          "/srv/ipa/data:/data:Z"
          "/sys/fs/cgroup:/sys/fs/cgroup:ro"
        ];
        environment = {
          IPA_SERVER_HOSTNAME = "ipa.${domain}";
          IPA_SERVER_IP = ipaContainerIp;
        };
        environmentFiles = [
          config.sops.secrets."server/ipa_admin_pw".path # Contains IPA_SERVER_INSTALL_OPTS="--realm=EXAMPLE.COM --ds-password=... --admin-password=... --setup-dns --auto-forwarders --unattended"
        ];
        ports = [
          "${ipaContainerIp}:53:53/tcp"
          "${ipaContainerIp}:53:53/udp"
          "${ipaContainerIp}:80:80/tcp"
          "${ipaContainerIp}:443:443/tcp"
          "${ipaContainerIp}:88:88/tcp"
          "${ipaContainerIp}:88:88/udp"
          "${ipaContainerIp}:389:389/tcp"
          "${ipaContainerIp}:636:636/tcp"
          "${ipaContainerIp}:464:464/tcp"
          "${ipaContainerIp}:464:464/udp"
        ];
        extraOptions = [
          "--systemd=always"
          "--tmpfs=/run"
          "--tmpfs=/tmp"
          "--sysctl=net.ipv6.conf.all.disable_ipv6=0"
        ];
      };
    };
  };
}
