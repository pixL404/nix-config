{
  config,
  lib,
  ...
}:
let
  service = "mosquitto";
  cfg = config.homelab.services.${service};
  homelab = config.homelab;
in
{
  options.homelab.services.${service} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      description = "Enable ${service}";
      default = config.homelab.services.home-assistant.enable;
    };
    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/data/${service}";
    };
    url = lib.mkOption {
      type = lib.types.str;
      default = "${service}.${homelab.baseDomain}";
    };
  };
  config = lib.mkIf cfg.enable {
    services.${service} = {
      enable = true;
      dataDir = cfg.dataDir;

      listeners = [
        {
          acl = [ "pattern readwrite #" ];
          omitPasswordAuth = true;
          settings.allow_anonymous = true;
        }
      ];
    };
  };
}
