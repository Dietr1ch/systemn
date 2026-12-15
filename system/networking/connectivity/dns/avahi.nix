{
  config,
  pkgs,
  lib,
  ...
}:

let
  helpers = import ../../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.avahi
    # ~/Projects/nixpkgs/nixos/modules/services/networking/avahi-daemon.nix
    #
    # NOTE: We prefer using systemd's resolved, but have to use avahi to publish services
    avahi = {
      enable = lib.mkDefault true;

      # Don't use the NSS (Name Service Switch) plugin. Let resolved handle resolving.
      nssmdns4 = true;
      # Whether to enable the mDNS NSS plug-in for IPv6.
      # Enabling it allows applications to resolve names in the .local domain by
      # transparently querying the Avahi daemon.
      # Due to the fact that most mDNS responders only register local IPv4
      # addresses, most user want to leave this option disabled to avoid long
      # timeouts when applications first resolve the none existing IPv6 address.
      nssmdns6 = false;

      openFirewall = true;

      # https://search.nixos.org/options?channel=unstable&query=services.avahi.settings
      # man:avahi-daemon.conf(5)
      settings = {
        server = {
          use-ipv4 = true;
          use-ipv6 = true;
        }; # ..services.avahi.settings.server

        publish = {
          # Enable publishing
          disable-publishing = false;

          disable-user-service-publishing = false; # Publish custom SRV records

          publish-addresses = true; # Publish A/AAAA records. NOTE: NixOS defaults to false, unlike avahi.
          publish-domain = true; # NOTE: NixOS defaults to false, unlike avahi.
          publish-workstation = true; # Register a “_workstation._tcp” SRV record
        }; # ..services.avahi.settings.publish
      }; # ..services.avahi.settings
    }; # ..services.avahi

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {

        "0-ALLOW-avahi-lan" = [
          (match.user known.user.avahi)
          (match.bin "${pkgs.wol}/bin/wol")
          (match.net known.net.lan)
          (match.port 5353)
        ];

      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services

  system = {
    # /etc/nsswitch.conf
    nssDatabases = {
      hosts = lib.mkMerge [
        # (lib.mkOrder 1499 [ "dns" ])
        (lib.mkOrder 1501 [ "mdns4" ])
      ]; # ..system.nssDatabases.hosts
    }; # ..system.nssDatabases
  }; # ..system

  systemd = {
    services = {
      "avahi-cname" = {
        description = "Publish CNAME records for host via Avahi";
        after = [
          "network.target"
          "network-online.target"
          "avahi-daemon.service"
        ];
        wants = [
          "network-online.target"
        ];
        requires = [
          "avahi-daemon.service"
        ];

        wantedBy = [ "multi-user.target" ];

        serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.go-avahi-cname}/bin/go-avahi-cname subdomain";
          Restart = "always";
          RestartSec = "5";
          User = "nobody";
        };
      }; # ..systemd.services."avahi-cname"
    }; # ..systemd.services
  }; # ..systemd
}
