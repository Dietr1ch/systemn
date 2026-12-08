{ config, pkgs, ... }:

let
  helpers = import ../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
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
          (match.port known.port.https)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # .services
}
