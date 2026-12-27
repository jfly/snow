{
  snow.services.ospi.nginxExtraConfig = ''
    set $backend ospi.ec;
  '';
  snow.services.ospi.proxyPass = "http://$backend:8080";
}
