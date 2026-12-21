{ pkgs, ... }:

{
  imports = [
    # ./gaming
    # ./media
    # ./programming
    ./shell

    ./sound.nix
  ];

  environment = {
    systemPackages = with pkgs; [
      home-manager
      xdg-ninja
      xdg-user-dirs
    ];
  };
}
