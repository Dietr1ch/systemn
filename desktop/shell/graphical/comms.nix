{ config, pkgs, ... }:

let
  helpers = import ../../../system/networking/connectivity/vpn/netbird/helpers.nix {
    inherit config pkgs;
  };
  inherit (helpers) mkList match;
in
{
  # https://search.nixos.org/options?channel=unstable&query=programs.thunderbird
  programs = {
    thunderbird = {
      enable = true;
    };
  };

  environment = {
    systemPackages = with pkgs; [
      telegram-desktop
    ];
  };

  services = {
    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      # TODO: Consider rejecting HTTP traffic
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-telegram-https" = [
          (match.bin "${pkgs.telegram-desktop}/bin/.Telegram-wrapped")
          (match.port_.https)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # .services
}
