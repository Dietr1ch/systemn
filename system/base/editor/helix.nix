{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      steelix
      steel-language-server
    ]; # ..environment.systemPackages
  }; # ..environment
}
