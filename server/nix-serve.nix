{
  config,
  lib,
  pkgs,
  ...
}:

{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=nix-serve
    nix-serve = {
      enable = true;

      package = (
        if pkgs.stdenv.hostPlatform.isx86_64 then
          pkgs.nix-serve-ng # https://github.com/aristanetworks/nix-serve-ng
        else
          pkgs.nix-serve
      );

      # Listens on http://127.0.0.1:5000
      bindAddress = "127.0.0.1";
      port = 5000;

      openFirewall = true;
      extraParams = lib.concatStringsSep " " [
        "--priority 35" # Slightly higher priority than https://cache.nixos.org/nix-cache-info
      ];

      # ../secrets.nix
      # Generate keys with,
      # sudo nix-store \
      #   --generate-binary-cache-key \
      #   "nix-store--$(hostname)" \
      #   /var/nix-store-private.pem \
      #   /var/nix-store-public.pem
      # secretKeyFile = "/var/nix-store-private.pem";
    }; # ..services.nix-serve

    nginx = {
      virtualHosts = {
        # nix.$HOSTNAME.$DOMAIN
        "nix.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # nix.$HOSTNAME.local
              "nix.${config.networking.hostName}.local"
            ];

          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:${toString config.services.nix-serve.port}";

              # proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/nix-serve.nix)
                # -------
                keepalive_timeout 300;
                proxy_max_temp_file_size 0;
                sendfile           on;
                sendfile_max_chunk 10000M;
                tcp_nodelay       on;
                tcp_nopush on;
              '';
            };
          };
        };
      };
    }; # ..services.nginx
  }; # ..services

  networking = {
    extraHosts = ''
      127.0.0.1 nix.${config.networking.hostName}.${config.networking.domain}
    '';
  }; # ..networking
}
