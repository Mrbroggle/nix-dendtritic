{
  # Pin claude-code ahead of nixpkgs. To bump:
  #   curl -fsSL https://downloads.claude.ai/claude-code-releases/$(curl -fsSL https://downloads.claude.ai/claude-code-releases/latest)/manifest.zst.json -o modules/base/claude-code-manifest.json
  flake.nixosModules.base = {lib, ...}: {
    nixpkgs.overlays = [
      (final: prev: {
        claude-code = prev.claude-code.override {
          manifest = lib.importJSON ./claude-code-manifest.json;
        };
      })
    ];
  };
}
