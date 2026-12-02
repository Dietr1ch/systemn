{ config, lib, ... }:

# https://wiki.nixos.org/wiki/Prometheus
{
  services = {
    prometheus = {
      exporters = {
        # https://search.nixos.org/options?channel=unstable&query=services.prometheus.exporters.node
        node = {
          enable = true;

          # Listens on http://localhost:9100/
          # listenAddress = "0.0.0.0";
          # port = 9100;

          # Collectors in addition to the default ones,
          # - https://github.com/prometheus/node_exporter#enabled-by-default
          # - https://github.com/prometheus/node_exporter#disabled-by-default
          enabledCollectors = [
            "processes"
            "systemd"
          ];
        };
      };

      # https://search.nixos.org/options?channel=unstable&query=services.prometheus.scrapeConfigs
      scrapeConfigs = [
        {
          job_name = "self-node";
          static_configs = [
            {
              targets = [
                "127.0.0.1:${toString config.services.prometheus.exporters.node.port}"
              ];
            }
          ];
        }
      ];

    };
  };

  networking = {
    hosts = {
      "127.0.0.1" = [
        # prometheus.$HOSTNAME.$DOMAIN
        "prometheus.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # prometheus.$HOSTNAME.local
        "prometheus.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
