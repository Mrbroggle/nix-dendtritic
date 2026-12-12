{
  # Official Claude Desktop .deb from Anthropic's apt repo, repackaged for NixOS.
  # To bump: grep the latest Version/SHA256 from
  # https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
  flake.nixosModules.llm = {pkgs, ...}: let
    claude-desktop = pkgs.stdenv.mkDerivation rec {
      pname = "claude-desktop";
      version = "19.9903.1";

      src = pkgs.fetchurl {
        url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
        hash = "sha256-i2Fb7nNWBjZIq8yvjoITv9C+oJX1f7JUFdCrIHozOuM=";
      };

      nativeBuildInputs = with pkgs; [
        dpkg
        autoPatchelfHook
        makeWrapper
        wrapGAppsHook3
      ];

      buildInputs = with pkgs; [
        alsa-lib
        at-spi2-atk
        at-spi2-core
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libcap_ng
        libdrm
        libgbm
        libnotify
        libsecret
        libseccomp
        libxkbcommon
        nspr
        nss
        pango
        pipewire
        systemd
        xorg.libX11
        xorg.libXcomposite
        xorg.libXdamage
        xorg.libXext
        xorg.libXfixes
        xorg.libXrandr
        xorg.libXtst
        xorg.libxcb
      ];

      # Stubs the app uses to mask host GPU drivers; not meant to be linked.
      autoPatchelfIgnoreMissingDeps = [
        "libGLX_nvidia.so.0"
      ];

      dontWrapGApps = true;

      # setuid chrome-sandbox cannot be unpacked or used from the store.
      unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions --no-same-owner --exclude=./usr/lib/claude-desktop/chrome-sandbox";

      installPhase = ''
        runHook preInstall

        mkdir -p $out/bin $out/lib
        cp -r usr/lib/claude-desktop $out/lib/
        cp -r usr/share $out/

        makeWrapper $out/lib/claude-desktop/claude-desktop $out/bin/claude-desktop \
          "''${gappsWrapperArgs[@]}" \
          --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath (with pkgs; [libGL libnotify libsecret libappindicator-gtk3 pipewire])} \
          --prefix PATH : ${pkgs.lib.makeBinPath (with pkgs; [xdg-utils])} \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"

        runHook postInstall
      '';

      meta = {
        description = "Desktop application for Claude.ai";
        homepage = "https://claude.ai";
        license = pkgs.lib.licenses.unfree;
        platforms = ["x86_64-linux"];
        mainProgram = "claude-desktop";
      };
    };
  in {
    environment.systemPackages = [claude-desktop];
  };
}
