{ lib, ... }:

# https://wiki.nixos.org/wiki/Prometheus
# https://xeiaso.net/blog/prometheus-grafana-loki-nixos-2020-11-20/
{
  imports = [
    ./exporters/node.nix
    # ./exporters/ping.nix
  ];

  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.prometheus
    prometheus = {
      enable = true;

      # Listens on http://localhost:9090/
      # listenAddress = "0.0.0.0";
      # port = 9090;

      # retentionTime = lib.mkDefault "15d";

      # https://search.nixos.org/options?channel=unstable&query=services.prometheus.globalConfig
      globalConfig = {
        scrape_interval = lib.mkDefault "10s";
      };
    }; # ..services.prometheus
  }; # ..services

  programs.rust-motd.settings.service_status."prometheus" = "prometheus";
}
