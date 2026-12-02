{ ... }:

# Server setup
#
# TODO: Finish Netbird server setup
# TODO: Figure out how to make this reusable and expose in :/flake.nix
#
# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys
# - https://lukadeka.com/blog/setting-up-netbird-with-zitadel-on-nixos/
{
  services = {
    netbird = {
      # enable

      relay = {
        # enable

        # authSecretFile
        # environmentFile
        # openFirewall
        # package
        # settings
        # settings.log-level
      }; # ..services.netbird.relay

      server = {
        # enable
        # enableNginx

        # domain

        coturn = {
          # enable

          # password
          # user
        }; # ..services.netbird.server.coturn

        dashboard = {
          # enable

          # package
        }; # ..services.netbird.server.dashboard

        management = {
          # enable

          # package

          # logLevel
        }; # ..services.netbird.server.management

        signal = {
          # enable
          # enableNginx

          # package

          # logLevel
          # extraOptions
        }; # ..services.netbird.server.signal
      }; # ..services.netbird.server

      tunnels = {
        "<name>" = {
          # autoStart
          # config

          # port = 31500;

          # dir.runtime
          # dir.state

          # environment
          # hardened
          # logLevel
          # login.enable

          # ui.enable
        };
      }; # ..services.netbird.tunnels

      ui = {
        # enable

        # package
      }; # ..services.netbird.ui

      # useRoutingFeatures

    }; # .services.netbird
  }; # .services
}
