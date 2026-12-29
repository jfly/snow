{ config, pkgs, ... }:
let
  hassTokenKey = "hass-token";
in
{
  # The check tool runs in the nix build sandbox, and rightfully complains that
  # it cannot find our configured ``authorization.credentials_file.
  # `syntax-only` is better than no checking!
  services.prometheus.checkConfig = "syntax-only";

  clan.core.vars.generators.hass-api-token-for-prometheus = {
    prompts."token" = {
      description = ''
        An access token for prometheus to scrape metrics from Home Assistant.
        See "Long-lived access tokens" on <https://home-assistant.m/profile/security>.
      '';
      persist = true;
    };
  };

  systemd.services.prometheus.serviceConfig.LoadCredential = [
    "${hassTokenKey}:${config.clan.core.vars.generators.hass-api-token-for-prometheus.files.token.path}"
  ];

  services.prometheus = {
    # Scrape config from <https://www.home-assistant.io/integrations/prometheus/#full-example>.
    scrapeConfigs = [
      {
        job_name = "hass";
        scrape_interval = "60s";
        metrics_path = "/api/prometheus";
        authorization.credentials_file = "/run/credentials/${config.systemd.services.prometheus.name}/${hassTokenKey}";
        scheme = "https";
        static_configs = [
          {
            targets = [ "home-assistant.m" ];
            labels.alert_if_down = "true";
          }
        ];
      }
    ];

    ruleFiles = [
      (pkgs.writeText "hass.rules" (
        builtins.toJSON {
          groups = [
            {
              name = "hass";
              rules = [
                {
                  alert = "LongTimeNoUpdate";
                  # We currently only monitor "weather" devices, as they're important for our house thermostat.
                  # Other devices report in very infrequently, or just don't
                  # matter all that much. Feel free to expand this, or add more
                  # alerting for other critical devices.
                  expr = ''time() - hass_last_updated_time_seconds{entity=~`sensor\..*_weather_temperature`} > 12h'';
                  labels.severity = "urgent";
                  annotations.summary = "Have not received an update from {{ $labels.friendly_name }} in a while";
                }
                {
                  alert = "TemperatureDiscrepancyInNursery";
                  # We currently only monitor "weather" devices, as they're important for our house thermostat.
                  # Other devices report in very infrequently, or just don't
                  # matter all that much. Feel free to expand this, or add more
                  # alerting for other critical devices.
                  expr = ''1.8 * abs(hass_sensor_temperature_celsius{entity="sensor.northeast_bedroom_weather_temperature"} - on(domain) hass_sensor_temperature_celsius{entity="sensor.northeast_bedroom_crib_weather_temperature"}) > 2.5'';
                  labels.severity = "urgent";
                  annotations.summary = "There's a discrepancy between the temperature sensors in the nursery";
                }
                {
                  alert = "ChestFreezerTooWarm";
                  # Alert if the freezer goes above 5 Fahrenheit.
                  expr = ''1.8 * hass_sensor_temperature_celsius{entity="sensor.freezer_weather_temperature"} + 32 > 5'';
                  for = "5m";
                  labels.severity = "urgent";
                  annotations.summary = "Chest freezer appears to be too warm";
                }
                {
                  alert = "LowBattery";
                  # Ignore various house batteries, there's nothing to do if they go low.
                  expr = ''hass_sensor_battery_percent{entity!~"^(sensor.encharge_492429011653_battery|sensor.encharge_492431018388_battery|sensor.envoy_202418003343_battery)$"} < 25'';
                  labels.severity = "warning";
                  annotations.summary = "{{ $labels.friendly_name }} is low on battery";
                }
                {
                  alert = "DeviceNeedsUpdate";
                  expr = "hass_update_state != 0";
                  labels.severity = "warning";
                  annotations.summary = "{{ $labels.friendly_name }} has an update available";
                }
                {
                  alert = "DeviceGone";
                  # We ignore a few types of devices that are expected to not always be available.
                  # (Others I don't totally understand, such as the sensor.pelydryn_* entities. As
                  # far as I know, they should always be available.)
                  expr = "hass_entity_available{entity!~`^(sensor\.opensprinkler_.*|button\..*energy_reset|button\.slzb_mr5u_.*|button\..*_identify|button\.zigbee2mqtt_bridge_restart|notify\..*|media_player.receiver|binary_sensor.pattern|sensor\.pelydryn_.*)$`} == 0";
                  for = "30m";
                  labels.severity = "error";
                  annotations.summary = "{{ $labels.friendly_name }} not available";
                }
              ];
            }
          ];
        }
      ))
    ];
  };
}
