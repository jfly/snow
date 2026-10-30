{ config, ... }:
let
  inherit (config.snow) services;
in
{
  services.librespeed = {
    enable = true;
    domain = services.speedtest-cloud.fqdn;
    frontend = {
      enable = true;
      useNginx = false; # We use caddy instead. See below.
      contactEmail = "me@jfly.fyi";
    };
  };

  snow.services.speedtest-cloud.proxyPass = "http://127.0.0.1:${toString config.services.librespeed.settings.listen_port}";
}
