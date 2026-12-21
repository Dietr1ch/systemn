{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      steelix
      # steel
      # steel-language-server
    ]; # ..environment.systemPackages
  }; # ..environment
}
