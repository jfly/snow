{
  # Expose prometheus metrics at /api/prometheus.
  # <https://www.home-assistant.io/integrations/prometheus/>
  services.home-assistant.config = {
    prometheus.namespace = "hass";
  };
}
