# One wallpaper for the login screen (GDM). The desktop and lock screen read
# config/wallpaper.jpg straight from the repo; the login screen runs as the gdm
# user, which cannot read the home folder, so it gets a copy here on `rebuild`.
#
# GDM has no wallpaper setting. A tiny GNOME Shell extension, active only on
# the login screen, adds one CSS rule to its background (#lockDialogGroup).
{ lib, pkgs, ... }:
let
  uuid = "login-wallpaper@aurora-linux";
  extension = pkgs.runCommand "gnome-shell-extension-login-wallpaper" { } ''
    dir=$out/share/gnome-shell/extensions/${uuid}
    mkdir -p $dir
    cp ${../config/wallpaper.jpg} $dir/wallpaper.jpg
    cat > $dir/metadata.json <<EOF
    {
      "uuid": "${uuid}",
      "name": "Login wallpaper",
      "description": "Shows config/wallpaper.jpg behind the login screen.",
      "shell-version": ["50", "51"],
      "session-modes": ["gdm"]
    }
    EOF
    cat > $dir/extension.js <<'EOF'
    import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
    // Nothing to do: GNOME Shell loads stylesheet.css while this is enabled.
    export default class LoginWallpaper extends Extension {
        enable() {}
        disable() {}
    }
    EOF
    cat > $dir/stylesheet.css <<EOF
    #lockDialogGroup {
      background: #1d1f21 url("file://$dir/wallpaper.jpg");
      background-size: cover;
      background-position: center;
    }
    EOF
  '';
in
{
  environment.systemPackages = [ extension ];

  # Aurora locks the login screen's extension list to its top bar. A locked
  # dconf key cannot be added to from another database, so this replaces the
  # whole list. It repeats what GDM and Aurora put there (checked with
  # GDM 51.2 and Aurora 199800e9): after an `update`, compare with
  #   nixos/modules/services/display-managers/gdm.nix  (programs.dconf.profiles.gdm)
  #   Aurora's modules/aurora.nix                       (programs.dconf.profiles.gdm)
  programs.dconf.profiles.gdm.databases = lib.mkForce [
    { settings."org/gnome/login-screen".enable-smartcard-authentication = false; } # GDM
    "${pkgs.gdm}/share/gdm/greeter-dconf-defaults" # GDM
    {
      lockAll = true; # Aurora
      settings."org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = [ "aurora-topbar@aurorasilicon.org" uuid ];
      };
    }
  ];
}
