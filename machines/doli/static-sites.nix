{
  snow.reverseProxy = "caddy"; # <<<
  services.nginx.enable = false; # <<<

  # <<< TODO: make this dynamic so we're not hardcoding foo.example.com.
  # Need to get caddy running first, though :p >>>
  snow.services.foo.caddyExtraConfig = ''
    root /var/www/foo.example.com
    file_server
  '';
}
