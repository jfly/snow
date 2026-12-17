{ config, ... }:
let
  port = config.services.jackett.port;
in
{
  services.jackett.enable = true;

  snow.services.jackett.proxyPass = "http://${config.vpnNamespaces.wg.namespaceAddress}:${toString port}";

  systemd.services.jackett = {
    vpnConfinement = {
      enable = true;
      vpnNamespace = "wg";
    };
    snow.needsMntMedia = true;
  };

  vpnNamespaces.wg.portMappings = [
    {
      from = port;
      to = port;
      protocol = "tcp";
    }
  ];
}
