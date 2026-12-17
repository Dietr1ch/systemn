{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      deckcraft
      gridcraft
      pdfcraft
      wordcraft

      # BROKEN: libreoffice-qt6-fresh
      # libreoffice
      kdePackages.okular
    ];
  };
}
