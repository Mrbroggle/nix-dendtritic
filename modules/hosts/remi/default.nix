{
  inputs,
  config,
  self,
  ...
}: let
  username = "gradyb";
in {
  flake.nixosConfigurations.remi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.home-manager.nixosModules.home-manager
      inputs.authentik-nix.nixosModules.default
      config.flake.nixosModules.hostRemi
      {_module.args = {inherit username self;};}
    ];
  };
  flake.nixosModules.hostRemi = {pkgs, ...}: {
    nixpkgs.config.allowUnfree = true;
    networking.hostName = "remi";
    networking.hostId = "8425e349";
    imports = with config.flake.nixosModules;
      [
        secrets
        base
        systemd-boot
        tailscale
        networking
        stylix

        server
        ipa
        authentik
        psql
        synapse
        samba
        glance
        cgit
        caddy
        jellyfin
        arr
      ]
      ++ [
        {
          home-manager.users.${username}.imports = with config.flake.homeModules; [
            base
            shell
            helix
          ];
        }
      ];

    system.stateVersion = "25.05";
  };
}
