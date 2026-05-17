{ pkgs }:

let
  vte-overlay = final: prev: {
    vte = prev.vte.overrideAttrs (oldAttrs: {
      patches = (oldAttrs.patches or [ ]) ++ [ ./fix-ctrl-c.patch ];
    });
  };

  vte = (pkgs.lib.fix vte-overlay pkgs).vte;
  gnome-terminal = pkgs.gnome-terminal.override { inherit vte; };

  appId = "org.gnome.Terminal-${builtins.substring 0 8 (builtins.baseNameOf gnome-terminal)}";

  package = pkgs.writeShellScriptBin "gnome-terminal" ''
    is_dbus_service_present() {
      busctl --user --list | grep -q ${appId}
    }

    is_dbus_service_present || {
      ${gnome-terminal}/libexec/gnome-terminal-server --app-id ${appId} &

      for i in $(seq 0 24); do
        is_dbus_service_present && break
        sleep 0.01
      done
    }

    ${gnome-terminal}/bin/gnome-terminal --app-id ${appId} "$@"
  '';
in {
  inherit vte-overlay gnome-terminal;
}
