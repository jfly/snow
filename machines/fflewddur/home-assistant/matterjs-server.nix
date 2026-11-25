{ config, ... }:
{
  snow.services.matterjs.proxyPass = "http://localhost:${toString config.services.matterjs-server.port}";
  services.matterjs-server = {
    enable = true;
    port = 5580;
    extraArgs = [
      "--ble-proxy"
      # "--log-level=debug"
    ];
  };
}
