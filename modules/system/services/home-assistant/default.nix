{
  config,
  lib,
  ...
}:
let
  service = "home-assistant";
  cfg = config.homelab.services.${service};
  homelab = config.homelab;
in
{
  options.homelab.services.${service} = {
    enable = lib.mkEnableOption {
      description = "Enable ${service}";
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

      extraComponents = [
        "default_config"
        "isal"
        "esphome"
        "met"
        "radio_browser"
        "mqtt"
        "zha"
        "shelly"
      ];

      configWritable = true;
      configDir = cfg.dataDir;

      config = {
        default_config = { };

        homeassistant = {
          name = "Home";
          unit_system = "metric";
          time_zone = "Europe/Vienna";
        };
      };
    };
    services.caddy.virtualHosts."${cfg.url}" = {
      useACMEHost = homelab.baseDomain;
      extraConfig = ''
        @denied not client_ip private_ranges
        abort @denied

        reverse_proxy http://127.0.0.1:8123
      '';
    };
  };
}
