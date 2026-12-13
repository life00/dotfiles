{
  pkgs,
  lib,
  config,
  ...
}:
{
  programs.chromium = {
    enable = true;
    commandLineArgs = [ "--remote-debugging-port=9222" ];
  };
  programs.rofi = {
    enable = true;
    plugins = [
      pkgs.rofi-calc
      pkgs.rofi-emoji
    ];
    settings = {
      terminal = "ghostty";
      location = 0; # center
      font = "JetBrainsMono Nerd Font 12";
      modes = [
        "run"
        "drun"
        "window"
        "calc"
        "emoji"
      ];
      icon-theme = "ePapirus-Dark";
      show-icons = true;
      drun-display-format = "{icon} {name}";
      disable-history = false;
      hide-scrollbar = true;
      display-drun = " 󰀘  Apps ";
      display-run = " 󰵊  Run ";
      display-combi = " 󰵊  Run ";
      display-window = " 󰕰  Window";
      display-Network = " 󰤨  Network";
      sidebar-mode = false;
    };
    theme.window = {
      border-radius = 10;
      border-color = config.lib.formats.rasi.mkLiteral "#b7bdf8";
    };
  };

  services.dunst = {
    enable = true;
    settings = {
      global = {
        follow = "keyboard";
        frame_width = 1;
        separator_color = "frame";
        enable_recursive_icon_lookup = true;
        icon_theme = "Papirus-Dark";
        progress_bar = true;
        progress_bar_height = 10;
        progress_bar_frame_width = 1;
        progress_bar_min_width = 150;
        progress_bar_max_width = 300;
        corner_radius = 10;
        gap_size = 5;
        icon_corner_radius = 8;
        progress_bar_corner_radius = 5;
        script = "${pkgs.writeShellScript "dunst-sound" ''
          exec ${pkgs.pipewire}/bin/pw-play ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/dialog-information.oga
        ''}";
      };
    };
  };

  xdg.configFile."dunst/dunstrc.d/10-frame.conf".text = ''
    [global]
    frame_color = "#b7bdf8"
  '';

  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
    [filechooser]
    cmd=lf-wrapper.sh
    env=TERMCMD=ghostty --class=lf.float -e
    default_dir=${config.xdg.userDirs.download}
    save_mode=default
  '';

  wayland.windowManager.sway = {
    enable = true;
    package = lib.mkForce null;
    systemd = {
      enable = true;
      dbusImplementation = "broker";
    };

    config = {
      modifier = "Mod4";
      terminal = "ghostty";
      menu = "rofi -terminal ghostty -show combi -combi-modes drun"; # run -modes combi
      fonts = {
        names = [ "JetBrainsMono NFM" ];
        size = 11.0;
      };

      window = {
        titlebar = false;
        border = 1;
        hideEdgeBorders = "smart";
        commands = [
          {
            command = "floating enable, resize set 50 ppt 50 ppt, move position center";
            criteria = {
              app_id = "mpv";
            };
          }
          {
            command = "floating enable, resize set 50 ppt 50 ppt, move position center";
            criteria = {
              app_id = "imv";
            };
          }
          {
            command = "floating enable, resize set 50 ppt 50 ppt, move position center";
            criteria = {
              app_id = "lf.float";
            };
          }
          {
            command = "move scratchpad";
            criteria = {
              app_id = "ghostty.float";
            };
          }
          {
            command = "scratchpad show";
            criteria = {
              app_id = "ghostty.float";
            };
          }
          {
            command = "focus_on_window_activation none";
            criteria = {
              app_id = "brave-browser";
            };
          }
          {
            command = "inhibit_idle fullscreen";
            criteria = {
              app_id = "chromium-browser";
            };
          }
        ];
      };

      floating = {
        criteria = [
          { app_id = "pavucontrol"; }
          { app_id = "nm-connection-editor"; }
          { app_id = "ghostty.float"; }
          { app_id = "opensnitch_ui"; }
          { app_id = "python3"; }
          { instance = "r_x11"; }
        ];
      };

      # catppuccin.sway colors are automatically included
      colors = {
        background = "$crust";
        focused = {
          border = "$lavender";
          background = "$crust";
          text = "$text";
          indicator = "$sapphire";
          childBorder = "$lavender";
        };
        focusedInactive = {
          border = "$surface1";
          background = "$crust";
          text = "$text";
          indicator = "$surface1";
          childBorder = "$surface1";
        };
        unfocused = {
          border = "$mantle";
          background = "$crust";
          text = "$text";
          indicator = "$mantle";
          childBorder = "$crust";
        };
        urgent = {
          border = "$maroon";
          background = "$crust";
          text = "$text";
          indicator = "$maroon";
          childBorder = "$maroon";
        };
      };

      gaps = {
        inner = 5;
        left = 0;
        right = 0;
        top = 0;
        bottom = 0;
        smartBorders = "on";
        smartGaps = "on";
      };

      output = {
        "*" = {
          bg = "${pkgs.nixos-artwork.wallpapers.catppuccin-macchiato}/share/backgrounds/nixos/nixos-wallpaper-catppuccin-macchiato.png fill";
        };
        "DP-1" = {
          resolution = "1920x1080";
          position = "0,0";
        };
        "eDP-1" = {
          resolution = "2560x1600";
          scale = "2";
          position = "320,1080";
        };
      };

      workspaceOutputAssign = [
        {
          workspace = "1";
          output = "DP-1";
        }
        {
          workspace = "2";
          output = "DP-1";
        }
        {
          workspace = "3";
          output = "eDP-1";
        }
        {
          workspace = "4";
          output = "eDP-1";
        }
      ];

      input = {
        "*" = {
          tap = "enabled";
          xkb_layout = "us,ru";
          xkb_options = "caps:escape_shifted_capslock";
          natural_scroll = "enabled";
        };
        "type:touchpad" = {
          dwt = "disabled";
        };
      };

      seat.seat0 = {
        hide_cursor = "10000";
      };

      keybindings = lib.mkOptionDefault {
        # emitted last in extraConfig so Mod4+1 is the first workspace bindsym:
        # sway names a new output's initial workspace from the first one
        "Mod4+0" = null;
        # launcher on space
        "Mod4+space" = "exec ${config.wayland.windowManager.sway.config.menu}";
        "Mod4+d" = null;
        # focus/floating toggle
        "Mod1+space" = "focus mode_toggle";
        "Mod1+Shift+space" = "floating toggle";
        "Mod4+Shift+space" = null;
        # floating terminal
        "Mod4+Shift+Return" = "exec ghostty --class=ghostty.float";
        # scratchpad
        "Mod4+m" = "scratchpad show";
        "Mod4+Shift+m" = "move scratchpad";
        "Mod4+minus" = null;
        "Mod4+Shift+minus" = null;
        # workspace prev/next
        "Mod4+p" = "workspace prev";
        "Mod4+n" = "workspace next";
        "Mod4+Tab" = "workspace back_and_forth";
        # move workspace to monitor above/below
        "Mod4+Ctrl+k" = "move workspace to output up";
        "Mod4+Ctrl+j" = "move workspace to output down";
        # reload
        "Mod4+Shift+r" = "reload";
        "Mod4+Shift+c" = null;
        # close window; exit sway
        "Mod4+q" = "kill";
        "Mod4+Shift+q" = "exec swaynag -t warning -m 'Exit Sway?' -B 'Yes, exit sway' 'swaymsg exit'";
        "Mod4+Shift+e" = null;

        # fn keys
        "--locked XF86MonBrightnessDown" =
          "exec notify-send -i display-brightness -h string:x-dunst-stack-tag:bl -h int:value:$(brightnessctl set 2%- | grep -o '[0-9]*%' | tr -d %) \"display brightness decreased\"";
        "--locked XF86MonBrightnessUp" =
          "exec notify-send -i display-brightness -h string:x-dunst-stack-tag:bl -h int:value:$(brightnessctl set 2%+ | grep -o '[0-9]*%' | tr -d %) \"display brightness increased\"";
        "--locked Shift+XF86MonBrightnessDown" =
          "exec notify-send -i input-keyboard -h string:x-dunst-stack-tag:kbl -h int:value:$(brightnessctl -d kbd_backlight set 2%- | grep -o '[0-9]*%' | tr -d %) \"keyboard brightness decreased\"";
        "--locked Shift+XF86MonBrightnessUp" =
          "exec notify-send -i input-keyboard -h string:x-dunst-stack-tag:kbl -h int:value:$(brightnessctl -d kbd_backlight set 2%+ | grep -o '[0-9]*%' | tr -d %) \"keyboard brightness increased\"";
        "--locked XF86AudioLowerVolume" =
          "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%- && notify-send -i audio-volume-high -h string:x-dunst-stack-tag:vol -h int:value:$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}') \"volume decreased\"";
        "--locked XF86AudioRaiseVolume" =
          "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ && notify-send -i audio-volume-high -h string:x-dunst-stack-tag:vol -h int:value:$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}') \"volume increased\"";
        "--locked Shift+XF86AudioLowerVolume" =
          "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ 1 && notify-send -i audio-volume-muted -h string:x-dunst-stack-tag:vol \"audio output muted\"";
        "--locked Shift+XF86AudioRaiseVolume" =
          "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && notify-send -i audio-volume-high -h string:x-dunst-stack-tag:vol \"audio output unmuted\"";
        "--locked XF86AudioMute" =
          "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && notify-send -i audio-volume-muted -h string:x-dunst-stack-tag:vol \"audio output toggled\"";
        "--locked XF86AudioPrev" =
          "exec mpc prev && notify-send -i media-skip-backward \"playing previous song in queue\"";
        "--locked XF86AudioPlay" =
          "exec mpc toggle && notify-send -i media-playback-start \"toggled current audio stream\"";
        "--locked XF86AudioNext" =
          "exec mpc next && notify-send -i media-skip-forward \"playing next song in queue\"";
        "--locked Shift+XF86AudioPrev" =
          "exec playerctl --all-players --ignore-player=mpd previous && notify-send -i media-skip-backward \"other sources: previous track\"";
        "--locked Shift+XF86AudioPlay" =
          "exec playerctl --all-players --ignore-player=mpd play-pause && notify-send -i media-playback-start \"other sources: toggled playback\"";
        "--locked Shift+XF86AudioNext" =
          "exec playerctl --all-players --ignore-player=mpd next && notify-send -i media-skip-forward \"other sources: next track\"";
        "f4" = "exec /home/user/.bin/scsh";
        "--locked f9" =
          "exec swaymsg input \"*\" xkb_switch_layout next && notify-send -i preferences-desktop-keyboard \"keyboard layout changed\"";
        "f10" = "exec /home/user/.bin/powermenu";
        "f11" = "exec /home/user/.bin/tools";
        # magnifier; scroll bindings fire per axis event, flock keeps it to one instance
        "--whole-window Mod4+button4" =
          "exec flock -n $XDG_RUNTIME_DIR/wooz.lock wooz --mouse-track --invert-scroll";
      };

      startup = [
        { command = "usbguard-notifier"; }
        { command = "sleep 1 && usbguard_gui"; }
        { command = "nm-applet --indicator"; }
        { command = "mpc volume 50"; }
      ];

      bars = [
        {
          command = "${pkgs.waybar}/bin/waybar";
          position = "top";
          mode = "hide";
          hiddenState = "hide";
          extraConfig = "modifier Mod4";
        }
      ];
    };

    # config HM can't express
    extraConfig = ''
      titlebar_border_thickness 1
      titlebar_padding 1

      # swayfx
      corner_radius 10
      smart_corner_radius enable
      default_dim_inactive 0.1

      layer_effects "rofi" {
        corner_radius 10;
      }

      layer_effects "notifications" {
        corner_radius 10;
      }

      animation_duration_ms 100

      bindsym Mod4+0 workspace number 10

      # gesture bindings
      bindgesture swipe:right workspace prev
      bindgesture swipe:left workspace next
      bindgesture swipe:down exec /home/user/.bin/screenctl lock
      bindgesture swipe:up exec ${config.wayland.windowManager.sway.config.menu}

      bindswitch --locked lid:on exec /home/user/.bin/screenctl lock
    '';
  };

  programs.waybar = {
    enable = true;
    settings.mainBar = {
      bar_id = "bar-0";
      ipc = true;
      height = 27;
      modules-left = [
        "sway/workspaces"
        "sway/window"
        "sway/mode"
      ];
      modules-center = [
        "mpd"
        "pulseaudio"
        "disk"
        "memory"
        "temperature"
        "cpu"
        "network"
        "battery"
      ];
      modules-right = [
        "custom/updater"
        "backlight"
        "tray"
        "sway/language"
        "clock"
      ];
      margin-left = 0;
      margin-right = 0;
      margin-bottom = 0;

      "sway/workspaces" = {
        disable-scroll = false;
        all-outputs = false;
        format = "{icon}";
        format-icons = {
          "1" = "󱓞";
          "2" = "";
          "3" = "󱌣";
          "4" = "";
          "5" = "";
          "high-priority-named" = [
            "1"
            "2"
            "3"
            "4"
            "5"
          ];
          urgent = "";
          focused = "";
          visible = "";
          default = "";
        };
      };
      "sway/window" = {
        format = " {title}";
        max-length = 11;
        rewrite = {
          "" = "desktop";
        };
      };
      "sway/mode" = {
        format = "󰕮 {}";
      };
      mpd = {
        # format = "{elapsedTime:%M:%S}/{totalTime:%M:%S} {stateIcon}";
        format = "{stateIcon}";
        format-disconnected = "󰝛";
        format-stopped = "󰝛";
        on-click = "mpc toggle";
        on-click-right = "ghostty --class=ghostty.float -e ncmpcpp";
        smooth-scrolling-threshold = "0.1";
        on-scroll-down = "mpc seek +1%";
        on-scroll-up = "mpc seek -1%";
        interval = 10;
        state-icons = {
          paused = "󰝛";
          playing = "󰝚";
        };
        tooltip-format = "MPD (connected)";
        tooltip-format-disconnected = "MPD (disconnected)";
      };
      pulseaudio = {
        scroll-step = 0.1;
        reverse-scrolling = true;
        format = "{icon} {volume}% {format_source}";
        format-bluetooth = "{volume}% {icon} {format_source}";
        format-bluetooth-muted = "󰆪 {icon} {format_source}";
        format-muted = "󰆪 {format_source}";
        format-source = " {volume}%";
        format-source-muted = "";
        format-icons = {
          headphone = "";
          hands-free = "󰂑";
          headset = "󰂑";
          phone = "";
          portable = "";
          car = "";
          default = [
            ""
            ""
            ""
          ];
        };
        on-click = "pavucontrol";
      };
      disk = {
        interval = 60;
        format = "󰋊 {percentage_used}%";
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=disk";
      };
      memory = {
        interval = 5;
        format = " {}%";
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=mem";
      };
      temperature = {
        interval = 10;
        critical-threshold = 80;
        format = "{icon} {temperatureC}°C";
        format-icons = [
          ""
          ""
          ""
        ];
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=temp";
      };
      cpu = {
        interval = 5;
        format = "󰍛 {usage}%";
        tooltip = false;
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=cpu";
        on-click-right = "ghostty --class=ghostty.float -e btm -e --default_widget_type=proc";
      };
      network = {
        # interface = "wlp2*";
        format = " {bandwidthUpBytes}  {bandwidthDownBytes}";
        format-disconnected = "";
        tooltip-format = "Connected";
        tooltip-format-disconnected = "Disconnected";
        interval = 5;
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=net";
      };
      battery = {
        bat = "macsmc-battery";
        interval = 30;
        states = {
          fine = 80;
          caution = 60;
          warning = 40;
          critical = 20;
        };
        format = "{icon}  {capacity}%";
        format-icons = [
          ""
          ""
          ""
          ""
          ""
        ];
        format-full = "󰉁";
        format-charging = "󰛕 {capacity}%";
        tooltip-format-full = "Plugged";
        on-click = "ghostty --class=ghostty.float -e btm -e --default_widget_type=battery";
      };
      "custom/updater" = {
        interval = 60;
        tooltip = true;
        exec = "echo 󰏗 $(wc -l < /home/user/etc/cache/updater/list 2>/dev/null)";
        on-click-right = "/etc/awecron/updater/update";
        on-click = "ghostty --class=ghostty.float -e /etc/awecron/updater/apply";
      };
      backlight = {
        format = "{icon} {percent}%";
        format-icons = [
          "󰃞"
          "󰃠"
        ];
        on-scroll-down = "light -A 1";
        on-scroll-up = "light -U 1";
      };
      tray = {
        spacing = 10;
      };
      "sway/language" = {
        format = " {short}";
        on-click = "swaymsg input '*' xkb_switch_layout next";
        min-length = 4;
      };
      clock = {
        tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
        format = " {:%H:%M}";
        format-alt = "󰃰 {:%A, %B %d}";
        on-click-right = "ghostty --class=ghostty.float -e khal interactive";
      };
    };

    # catppuccin @palette vars
    style = ''
      * {
        border: none;
        font-family: JetBrainsMono Nerd Font;
        font-size: 13px;
      }

      window#waybar {
        background-color: transparent;
        /*background-color: @surface0;*/
        border-bottom: 0px solid transparent;
        color: @text;
        transition-property: background-color;
        transition-duration: .5s;
      }

      window#waybar.hidden {
        opacity: 0.2;
      }

      #workspaces,
      #mode,
      #disk,
      #cpu,
      #memory,
      #temperature,
      #custom-bemenu,
      #custom-media,
      #custom-fans,
      #clock,
      #idle_inhibitor,
      #window,
      #language,
      #pulseaudio,
      #backlight,
      #battery,
      #custom-updater,
      #network,
      #mpd,
      #tray {
        background-color: @mantle;
        padding: 0 10px;
        margin: 2px 4px 5px 4px;
        border: 1px solid @accent;
        border-radius: 90px;
        background-clip: padding-box;
      }

      #workspaces button {
        padding: 0 5px;
        min-width: 20px;
        color: @surface1;
      }

      /* This is supposed to remove that white color when hovering over the buttons but it simply does not work.*/
      #workspaces button:hover {
        background-color: @mantle;
      }

      #workspaces button.visible {
        color: @sapphire;
      }

      #workspaces button.urgent {
        color: @red;
      }

      #cpu {
        color: @red;
      }

      #memory {
        color: @pink;
      }

      #temperature {
        color: @maroon;
      }

      #temperature.critical {
        background-color: @red;
        color: @base;
      }

      #pulseaudio {
        color: @teal;
      }

      #custom-updater {
        color: @mauve;
      }

      #custom-media {
        background-color: @green;
        color: @base;
      }

      #clock {
        color: @accent;
      }

      #idle_inhibitor {
        color: @text;
      }

      #idle_inhibitor.activated {
        background-color: @text;
        color: @base;
      }

      #language {
        color: @flamingo;
      }

      #backlight {
        color: @peach;
      }

      #battery {
        color: @green;
      }

      #battery.charging, #battery.full {
        color: @teal;
      }

      #battery.fine:not(.charging) {
          color: @yellow;
      }

      #battery.caution:not(.charging) {
          color: @peach;
      }

      #battery.warning:not(.charging) {
          color: @maroon;
      }

      #battery.critical:not(.charging) {
          color: @red;
      }

      #mpd.playing {
        color: @pink;
      }
      #mpd.paused {
        color: @maroon;
      }

      #mpd.stopped {
        color: @red;
      }

      #mpd.disconnected {
        color: @red;
      }

      #network {
        color: @sky;
      }

      #network.linked {
       color: @green;
      }

      #network.disconnected {
          color: @red;
      }

      #mode {
        color: @red;
      }

      #disk {
        color: @yellow;
      }

      #window {
        color: @blue;
      }
    '';
  };

  programs.swaylock = {
    enable = true;
    package = lib.mkForce null;
    settings = {
      font = "JetBrainsMono Nerd Font";
      font-size = 28;
      image = "${../wallpapers}/dark-cat.png";
      scaling = "fill";
      ignore-empty-password = true;
      indicator-y-position = 740;
      indicator-caps-lock = true;
    };
  };

  services.swayidle = {
    enable = true;
    # graphical-session.target is reached by the xsession wrapper before sway
    # exports WAYLAND_DISPLAY; sway-session.target starts after import-environment
    systemdTargets = [ "sway-session.target" ];
    timeouts = [
      {
        timeout = 120;
        command = "/home/user/.bin/screenctl off";
        resumeCommand = "/home/user/.bin/screenctl on";
      }
      {
        timeout = 130;
        command = "/home/user/.bin/screenctl lock";
        resumeCommand = "/home/user/.bin/screenctl on";
      }
    ];
    events.before-sleep = "/home/user/.bin/screenctl lock";
  };

  systemd.user.services.lid-awake = {
    Unit.Description = "Lock instead of suspend on lid close";
    # the notification lives as long as the inhibitor; SIGINT makes notify-send
    # close it on stop, and dismissing it stops the service
    Service = {
      ExecStart = "${pkgs.systemd}/bin/systemd-inhibit --what=handle-lid-switch --who=lid-awake --why=lock-only ${pkgs.libnotify}/bin/notify-send -w -t 0 -i system-lock-screen 'lid close: lock only' 'sleep on lid close is disabled'";
      KillSignal = "SIGINT";
    };
  };

  services.opensnitch-ui.enable = true;
  systemd.user.services.opensnitch-ui = {
    Unit.After = lib.mkForce [ "sway-session.target" ];
    Unit.PartOf = lib.mkForce [ "sway-session.target" ];
    Install.WantedBy = lib.mkForce [ "sway-session.target" ];
  };

}
