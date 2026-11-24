{lib, ...}: {
  options.homelab = {
    domain = lib.mkOption {
      type = lib.types.str;
      default = "gradyb.dev";
    };
    ipaDomain = lib.mkOption {
      type = lib.types.str;
      default = "gradyb.dev";
    };
    ipaRealm = lib.mkOption {
      type = lib.types.str;
      default = "GRADYB.DEV";
    };
    serverLanIp = lib.mkOption {
      type = lib.types.str;
      default = "10.1.2.3";
    };
    ipaContainerIp = lib.mkOption {
      type = lib.types.str;
      default = "10.1.2.121";
    };
    mediaRoot = lib.mkOption {
      type = lib.types.str;
      default = "/srv/media";
    };
    cgitReposRoot = lib.mkOption {
      type = lib.types.str;
      default = "/srv/git";
    };
  };
}
