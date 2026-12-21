{ config, pkgs, ... }:

let
  helpers = import ../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  programs = {
    # https://search.nixos.org/options?channel=unstable&query=programs.ssh
    ssh = {
      startAgent = false;
    }; # ..programs.ssh

    # https://search.nixos.org/options?channel=unstable&query=programs.mosh
    mosh = {
      enable = true;
    }; # ..programs.mosh

    # Key agents on ../../security/yubikey.nix

    # https://search.nixos.org/options?channel=unstable&query=programs.gnupg
    gnupg = {
      # https://search.nixos.org/options?channel=unstable&query=programs.gnupg.agent
      agent = {
        enable = true;

        # pinentryPackage = "??"; # Set by the desktop environment.

        enableSSHSupport = true;
        enableExtraSocket = true;
        enableBrowserSocket = true;

        # https://www.gnupg.org/documentation/manuals/gnupg26/gpg-agent.1.html
        settings = {
          "default-cache-ttl" = 1 * 60; # Keep entries for 1m after each use.
          "max-cache-ttl" = 15 * 60; # Cache entries expire after 15m.
        }; # ..programs.gnupg.agent.settings
      }; # ..programs.gnupg.agent

      # https://search.nixos.org/options?channel=unstable&query=programs.gnupg.dirmngr
      dirmngr = {
        enable = true;
      }; # ..programs.gnupg.dirmngr
    }; # ..programs.gnupg
  }; # ..programs

  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.openssh
    # /etc/systemd/system/sshd.service
    openssh = {
      enable = true;

      # TODO: Make lazy once switch-to-configuration-ng handles switcher properly.
      # startWhenNeeded = true;

      # https://search.nixos.org/options?channel=unstable&query=services.openssh.settings
      # /etc/ssh/sshd_config
      # man:sshd_config(5)
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        ChallengeResponseAuthentication = false;
        PermitRootLogin = "no";
        PubkeyAuthentication = true;

        # https://wiki.gnupg.org/AgentForwarding
        StreamLocalBindUnlink = "yes";

        # Remote Environment
        # In sync with ~/Projects/nixland/core/ssh.nix
        # In sync with ~/Projects/nixland/shell/fish.nix
        AcceptEnv = [
          "LANG"
          "LC_*"
          "ROAMING_SSH_HOSTNAME"
        ];

        Banner = builtins.toFile "ssh_banner" config.networking.hostName;
      };
    }; # ..services.openssh

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-ssh-lan" = [
          (match.bin "${pkgs.openssh}/bin/ssh")
          (match.net known.net.lan)
          (match.port known.port.ssh)
        ];
        "0-ALLOW-wol-wakeup-IPv4" = [
          (match.bin "${pkgs.wol}/bin/wol")
          (match.host "255.255.255.255")
          (match.port 40000)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services

  systemd = {
    services = {
      sshd = {
        # https://www.freedesktop.org/software/systemd/man/systemd.service.html
        serviceConfig = {
          "OOMScoreAdjust" = -1000;
        };
      };
    };
  }; # ..systemd

  environment = {
    systemPackages = with pkgs; [
      paperkey
      pinentry-curses
      pinentry-qt

      sshfs-fuse
    ];
  }; # ..environment
}
