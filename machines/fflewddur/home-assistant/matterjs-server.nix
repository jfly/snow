{ config, ... }:
{
  snow.services.matterjs.proxyPass = "http://localhost:${toString config.services.matterjs-server.port}";
  services.matterjs-server = {
    enable = true;
    port = 5580;
    extraArgs = [
      "--ble-proxy"
      "--enable-time-sync"
      # "--log-level=debug"
    ];
  };
}
