{ config, ... }:
let
  port = config.services.bazarr.settings.general.port;
in
{
  services.bazarr = {
    enable = true;
    group = "media";
  };

  snow.services.bazarr.proxyPass = "http://${config.vpnNamespaces.wg.namespaceAddress}:${toString port}";

  systemd.services.bazarr = {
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
