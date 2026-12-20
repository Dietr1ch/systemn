{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      emacs-pgtk
      emacsclient-commands

      emacs-all-the-icons-fonts

      emacs-lsp-booster
      ghostty
      graphviz
      sqlite
    ]; # ..environment.systemPackages
  }; # ..environment
}
