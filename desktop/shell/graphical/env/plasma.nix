{
  config,
  pkgs,
  lib,
  ...
}:

# ~/Projects/nixpkgs/nixos/modules/services/desktop-managers/plasma6.nix

let
  helpers = import ../../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  programs = {
    # ~/Projects/nixpkgs/nixos/modules/programs/xwayland.nix
    xwayland.enable = lib.mkDefault false; # TODO: Drop xwayland when feasible
    # ~/Projects/nixpkgs/nixos/modules/programs/kdeconnect.nix
    # https://search.nixos.org/options?channel=unstable&query=programs.kdeconnect
    kdeconnect.enable = true;

    # https://search.nixos.org/options?channel=unstable&query=programs.kde-pim
    kde-pim = {
      enable = lib.mkForce false;

      kmail = lib.mkDefault false;
      kontact = lib.mkDefault false;
      merkuro = lib.mkDefault false;
    };

    chromium.enablePlasmaBrowserIntegration = true;
  };

  services = {
    xserver.enable = lib.mkForce false;
    orca.enable = lib.mkForce false; # No screenreading, sorry :(

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      # https://search.nixos.org/options?channel=unstable&query=services.opensnitch.rules
      rules = builtins.mapAttrs mkList {

        "0-ALLOW-kdeconnect-lan" = [
          (match.bin "${lib.getBin pkgs.kdePackages.kdeconnect-kde}/bin/.kdeconnectd-wrapped")
          (match.net known.net.lan)
        ];

        "0-ALLOW-kdeconnect-broadcast" = [
          (match.bin "${lib.getBin pkgs.kdePackages.kdeconnect-kde}/bin/.kdeconnectd-wrapped")
          (match.ip known.ip.v4.broadcast)
        ];

      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch

    displayManager = {
      defaultSession = "plasma";
    };

    desktopManager = {
      # ~/Projects/nixpkgs/nixos/modules/services/desktop-managers/plasma6.nix
      # https://search.nixos.org/options?channel=unstable&query=services.desktopManager.plasma6
      plasma6 = {
        enable = true;
      };
    };
  }; # ..services

  environment = {
    systemPackages = with pkgs; [
      # Qt
      qt6.qtwayland
      kdePackages.kwayland
      kdePackages.qtbase

      wayland-protocols
      kdePackages.plasma-wayland-protocols
      kdePackages.wayland-protocols
      # BROKEN: kdePackages.wayqt

      kdePackages.plasma-pa # NOTE: Enabled through Pulse Audio, hardware.pulseaudio.enable. Audio applet (https://bbs.archlinux.org/viewtopic.php?id=273969)
      kdePackages.plasma-nm # NOTE: Enabled through NetworkManager, networking.networkmanager.(enable)

      kdePackages.polkit-kde-agent-1

      kdePackages.kleopatra
      # Vaults
      # TODO: Add cryfs once v2 comes out and restores FUSE 3 support
      cryptsetup
      kdePackages.plasma-vault

      # Dolphin
      kdePackages.dolphin
      kdePackages.dolphin-plugins
      kdePackages.filelight
      kdePackages.kio
      kdePackages.kio-fuse
      kdePackages.kio-gdrive
      kdePackages.kio-zeroconf
      kdePackages.kaccounts-integration
      kdePackages.kaccounts-providers
      kdePackages.accounts-qt

      # KDE Connect
      kdePackages.kdeconnect-kde
      kdePackages.plasma-browser-integration

      # Remote screen/desktop
      kdePackages.krdc

      # Theme
      kdePackages.breeze
      # kdePackages.breeze-grub
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      kdePackages.breeze-plymouth

      # Ark
      kdePackages.ark
      # Compression tools on (:/system/files/compression.nix)
    ];

    plasma6 = {
      excludePackages = with pkgs.kdePackages; [
        akonadi
        akonadi-calendar
        akonadi-contacts
        akonadi-mime
        akonadi-search
        akonadiconsole
        akregator
        baloo
        baloo-widgets
        discover
        elisa # Simple music player aiming to provide a nice experience for its users
        kaddressbook
        kalarm
        kate # Text editor
        kdepim-runtime # Akonadi agents and resources
        kmahjongg # KMahjongg is a tile matching game for one or two players
        kmail
        kmines # KMines is the classic Minesweeper game
        knewstuff
        kontact
        konversation # User-friendly and fully-featured IRC client
        korganizer
        kpat # KPatience offers a selection of solitaire card games
        ksudoku # KSudoku is a logic-based symbol placement puzzle
        ktexteditor
        ktorrent # Powerful BitTorrent client
        libkgapi
        merkuro # Email client
      ];
    };
  };
  xdg = {
    portal = {
      enable = true;
      xdgOpenUsePortal = true;

      config = {
        # KDE
        # ===
        # man:portals.conf(5)
        # https://man.archlinux.org/man/portals.conf.5
        #
        # User configuration:
        # - ~/.config/xdg-desktop-portal/kde-portals.conf
        # - ~/.config/xdg-desktop-portal/portals.conf
        # - /etc/xdg/
        # - ~/.local/share/
        #
        # System configuration:
        # - /etc/xdg/xdg-desktop-portal/
        # - /etc/xdg/xdg-desktop-portal/kde-portals.conf
        # - /etc/xdg/xdg-desktop-portal/portals.conf
        #
        # KDE Defaults:
        # - /usr/share/xdg-desktop-portal/kde-portals.conf
        # - ${pkgs.plasma-workspace}/share/xdg-desktop-portal/kde-portals.conf
        kde = {
          # "org.freedesktop.impl.portal.Secret" = [
          #   "gnome-keyring"
          # ];
          # "org.freedesktop.portal.OpenURI" = [
          #   "librewolf"
          #   "firefox"
          #   "chromium"
          # ];
        };
      }; # ..xdg.portal.config

      extraPortals = with pkgs; [ kdePackages.xdg-desktop-portal-kde ];
    }; # ..xdg.portal
  }; # ..xdg

  # https://search.nixos.org/options?channel=unstable&show=qt
  qt = {
    enable = true;
    style = lib.mkDefault "breeze";
    platformTheme = lib.mkDefault "kde";
  };

  boot = {
    # https://search.nixos.org/options?channel=unstable&query=boot.loader
    loader = {
      # https://search.nixos.org/options?channel=unstable&query=boot.grub
      grub = {
        theme = lib.mkDefault "${pkgs.kdePackages.breeze-grub}/grub/themes/breeze";
      };
    };
  };
}
