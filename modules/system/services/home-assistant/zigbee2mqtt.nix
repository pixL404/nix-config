{
  config,
  lib,
  ...
}:
let
  service = "zigbee2mqtt";
  cfg = config.homelab.services.${service};
  homelab = config.homelab;
  zigbeeDongle = "/dev/serial/by-id/usb-ITead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_50512852ee9aef118466ad9061ce3355-if00-port0";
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
      default = "mqtt.${homelab.baseDomain}";
    };
  };
  config = lib.mkIf cfg.enable {
    # Grant zigbee2mqtt permission to access /dev/ttyUSB*
    users.users.zigbee2mqtt.extraGroups = [ "dialout" ];
    services.${service} = {
      enable = true;
      dataDir = cfg.dataDir;
      settings = {
        homeassistant.enabled = true;
        permit_join = false; # Toggle temporarily in the Zigbee2MQTT UI when pairing
        mqtt = {
          base_topic = service;
          server = "mqtt://localhost:1883";
        };
        serial = {
          port = zigbeeDongle;
          adapter = "zstack"; # Required for ZBDongle-P (TI CC2652P)
        };
        frontend = {
          enabled = true;
          port = 9999;
        };
      };
    };
    services.caddy.virtualHosts."${cfg.url}" = {
      useACMEHost = homelab.baseDomain;
      extraConfig = ''
        @denied not client_ip private_ranges
        abort @denied

        reverse_proxy http://127.0.0.1:${toString config.services.${service}.settings.frontend.port}
      '';
    };
  };
}
