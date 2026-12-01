{ config, ... }:

# https://wiki.nixos.org/wiki/Prometheus
{
  services = {
    prometheus = {
      exporters = {
        # https://search.nixos.org/options?channel=unstable&query=services.prometheus.exporters.ping
        ping = {
          enable = true;

          # Listens on http://localhost:9427/
          # listenAddress = "0.0.0.0";
          # port = 9427;

          # https://github.com/czerwonk/ping_exporter#config-file
          settings = {
            targets = [
              # DNS
              "1.1.1.1"
              "8.8.8.8"

              # US
              "google.com"
              "api.github.com"
              # Japan
              # "softbank.jp"
              # Russia
              # "yandex.ru"
            ];

            dns = {
              refresh = "2m15s";
              # nameserver = lib.mkDefault "127.0.0.55";
            };

            # Optional: Tune the ping behavior
            ping = {
              interval = "2s";
              timeout = "2s";
              history-size = 42;
              payload-size = 120;
            };
          };
        };
      };

      # https://search.nixos.org/options?channel=unstable&query=services.prometheus.scrapeConfigs
      scrapeConfigs = [
        {
          job_name = "self-ping";
          static_configs = [
            { targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.ping.port}" ]; }
          ];
        }
      ];

    };
  };
}
