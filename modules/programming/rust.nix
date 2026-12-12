{
  flake.nixosModules.rust = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      rustc
      cargo
      rust-analyzer
      clippy
      shader-slang
    ];
    environment.extraOutputsToInstall = ["dev"];
  };
}
