{
  pkgs,
  lib,
  config,
  ...
}:
let
  awecron = pkgs.callPackage ../pkgs/awecron { };
in
{
  # awecron cron daemon
  systemd.services.awecron = {
    description = "Awecron cron daemon";
    wantedBy = [ "multi-user.target" ];
    # jobs need the system tools (btrfs, hostname, nix, ...); notify-send is user-profile only
    path = [
      "/run/current-system/sw"
      pkgs.libnotify
    ];
    serviceConfig = {
      ExecStart = "${awecron}/bin/awecron";
      User = "root";
      Type = "simple";
      Restart = "always";
    };
  };

  # symlink awecron config to /etc/awecron/
  system.activationScripts.awecron = lib.stringAfter [ "users" ] ''
    cfgsrc="${./../extra/awecron}"
    mkdir -p /etc/awecron
    for f in "$cfgsrc"/*; do
      [ -f "$f" ] && ln -sfn "$f" "/etc/awecron/$(basename "$f")"
    done
    for d in "$cfgsrc"/*/; do
      [ -d "$d" ] || continue
      name=$(basename "$d")
      mkdir -p "/etc/awecron/$name"
      for f in "$d"/*; do
        [ -f "$f" ] && ln -sfn "$f" "/etc/awecron/$name/$(basename "$f")"
      done
    done
  '';

  # fix issues with OOM freezing my system
  services.earlyoom = {
    enable = true;
    freeSwapThreshold = 20;
  };

  # chromium reads battery presence/level from upower over dbus
  services.upower = {
    enable = true;
    criticalPowerAction = "PowerOff";
  };

  services.pipewire = {
    enable = true;
    # x11-bell segfaults pipewire whenever sway's lazy Xwayland exits
    extraConfig.pipewire."10-no-x11-bell"."context.properties"."module.x11.bell" = false;
    # a mono loopback stalls WirePlumber at startup
    extraConfig.pipewire."20-virtual-mic"."context.modules" = [
      {
        name = "libpipewire-module-loopback";
        args = {
          "node.description" = "Virtual Mic";
          "capture.props" = {
            "node.name" = "virtual-mic-sink";
            "node.description" = "Virtual Mic Sink";
            "media.class" = "Audio/Sink";
            "priority.session" = 0;
          };
          "playback.props" = {
            "node.name" = "virtual-mic";
            "media.class" = "Audio/Source";
            "priority.session" = 0;
          };
        };
      }
      {
        name = "libpipewire-module-loopback";
        args = {
          "node.description" = "Virtual Mic Monitor";
          "capture.props" = {
            "node.name" = "virtual-mic-monitor";
            "stream.capture.sink" = true;
            "target.object" = "virtual-mic-sink";
            # else it falls back to the default sink's monitor and feeds back
            "node.dont-reconnect" = true;
          };
          "playback.props" = {
            "node.name" = "virtual-mic-monitor.out";
            "node.passive" = true;
          };
        };
      }
    ];
  };

  # wireplumber hangs at shutdown
  systemd.user.services.wireplumber.serviceConfig.TimeoutStopSec = "5s";

  xdg.portal = {
    enable = true;
    wlr = {
      enable = true;
      settings.screencast = {
        chooser_type = "dmenu";
        chooser_cmd = "${pkgs.rofi}/bin/rofi -dmenu -p 'Select a source to share:'";
      };
    };
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-termfilechooser
    ];
    config.common = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
    };
  };

  # started on demand; devices/folders added via UI, state in etc/state
  services.syncthing = {
    enable = true;
    user = "user";
    configDir = "/home/user/etc/state/syncthing";
    openDefaultPorts = false;
    guiAddress = "127.0.0.1:8384";
  };
  systemd.services.syncthing.wantedBy = lib.mkForce [ ];

  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    modelsDir = "/opt/user/ollama";
    user = "user";
    group = "user";
    # duplicated in modules/users.nix; the module sets users.users.user.home from this
    home = "/home/user";
    environmentVariables = {
      OLLAMA_IGPU_ENABLE = "1";
      GGML_VK_VISIBLE_DEVICES = "0";
    };
    loadModels = [
      "smollm2:135m"
      "qwen3.5:4b"
      "granite4:micro-h"
      "qwen3.5:0.8b"
      "granite4:350m"
    ];
  };

  users.users.user.isSystemUser = lib.mkForce false;
  # module's ProtectHome=yes hides $HOME; read-only nests ReadWritePaths=/home/user
  systemd.services.ollama.serviceConfig.ProtectHome = lib.mkForce "read-only";

  # virtualization
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
    # containerd content store seals blobs with fs-verity, which reads back as
    # zeros on btrfs subpage mode (4k sectorsize under 16k pages)
    daemon.settings.features."containerd-snapshotter" = false;
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
    };
  };

  # fix qemu hypervisor issue
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/qemu-system-x86_64 - - - - ${pkgs.qemu_kvm}/bin/qemu-system-x86_64"
    "d /opt/user/ollama 0700 user user -"
  ];

  # login manager
  services.displayManager = {
    sessionPackages = [ pkgs.swayfx ];
    ly = {
      enable = true;
      x11Support = false;
      settings = {
        full_color = false;
        animation = "matrix";
        cmatrix_fg = 3;
        cmatrix_head_col = 16777224;
        bg = 0;
        fg = 8;
        border_fg = 5;
        error_fg = 16777218;
        bigclock = "en";
        clock = "%a %d %b  %H:%M";
        hide_version_string = true;
        session_log = "etc/state/ly-session.log";
        # xsession-wrapper pipes stdout/stderr into the journal
        # ly's shell session needs them on the tty
        setup_cmd = toString (
          pkgs.writeShellScript "ly-setup" ''
            [ "$XDG_SESSION_TYPE" = tty ] && export _DID_SYSTEMD_CAT=1
            exec ${config.services.displayManager.sessionData.wrapper} "$@"
          ''
        );
      };
    };
  };
}
