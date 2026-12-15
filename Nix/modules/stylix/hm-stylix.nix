{ ... }:
{
  imports = [ ./general-stylix.nix ];

  stylix.enable = true;

  gtk.colorScheme = "dark";
  stylix.targets.btop.enable = false;
  stylix.targets.kitty.enable = false;
  stylix.targets.zen-browser.enable = false;
  stylix.targets.vesktop.enable = false;
  stylix.targets.spicetify.enable = false;
  stylix.targets.river.enable = false; # river isn't used; its settings option was renamed upstream
}
