{config, ...}: let
  inherit (config.homelab) cgitReposRoot domain;
in {
  flake.nixosModules.cgit = {
    pkgs,
    config,
    lib,
    ...
  }: {
    users.users.git = {
      isSystemUser = true;
      group = "git";
      home = cgitReposRoot;
      shell = "${pkgs.git}/bin/git-shell";
      openssh.authorizedKeys.keys = [
      ];
    };
    users.groups.git = {};

    environment.etc."cgitrc".text = ''
      virtual-root=/
      css=/cgit.css
      logo=/cgit.png
      favicon=/favicon.ico
      enable-http-clone=1
      clone-url=https://git.${domain}/$CGIT_REPO_URL git@${domain}:$CGIT_REPO_URL
      enable-index-links=1
      enable-commit-graph=1
      enable-log-filecount=1
      enable-log-linecount=1
      root-title=Git Repositories
      root-desc=Self-hosted cgit instance
      remove-suffix=1
      scan-path=${cgitReposRoot}
    '';

    services.fcgiwrap.instances.cgit = {
      process = {
        user = "git";
        group = "git";
      };
      socket = {
        type = "unix";
        address = "/run/fcgiwrap-cgit.sock";
        user = "caddy";
        group = "caddy";
        mode = "0660";
      };
    };

    systemd.services.git-mirror-sync = {
      description = "Mirror upstream Git repositories into cgit";
      path = [pkgs.git pkgs.openssh];
      serviceConfig = {
        Type = "oneshot";
        User = "git";
        Group = "git";
      };
      script = ''
        mkdir -p ${cgitReposRoot}/mirrors
        MIRRORS=(
        )
        for entry in "''${MIRRORS[@]}"; do
          name="''${entry%%|*}"
          url="''${entry#*|}"
          target="${cgitReposRoot}/mirrors/$name"
          if [ ! -d "$target" ]; then
            git clone --mirror "$url" "$target"
          else
            git -C "$target" remote update --prune
          fi
        done
      '';
    };

    systemd.timers.git-mirror-sync = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnBootSec = "5m";
        OnUnitActiveSec = "1h";
      };
    };
  };
}
