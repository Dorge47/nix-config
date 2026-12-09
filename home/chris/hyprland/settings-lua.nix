{ lib, secrets, ... }:
let
  inherit (lib.generators) mkLuaInline;
  toLua = lib.generators.toLua { };

  terminal = "kitty";
  fileManager = "dolphin";
  menu = "ulauncher --no-window-shadow";
  mainMod = "SUPER";

  # Render a call with multiple positional arguments.
  args = values: { _args = values; };
  bind = keys: dispatcher: args [ keys (mkLuaInline dispatcher) ];
  bindWith = keys: dispatcher: options:
    args [ keys (mkLuaInline dispatcher) options ];
  exec = command: "hl.dsp.exec_cmd(${toLua command})";
  monitor = output: mode: position: { inherit output mode position; scale = 1; };
  bezier = name: x1: y1: x2: y2: args [ name {
    type = "bezier";
    points = [ [ x1 y1 ] [ x2 y2 ] ];
  } ];
  animation = leaf: speed: curve: style:
    { inherit leaf speed; enabled = true; bezier = curve; }
    // lib.optionalAttrs (style != null) { inherit style; };
  startupCommands = [
    "mako"
    "mpvpaper -v -o 'loop' DP-1 ~/Pictures/nix-wallpaper-moonscape.png"
    "mpvpaper -v -o 'loop' DP-3 ~/Pictures/nix-wallpaper-stripes-logo.png"
    "systemctl --user start hyprpolkitagent"
  ];
  workspaceBinds = lib.concatMap (i:
    let
      key = toString (if i == 10 then 0 else i);
      ws = toString i;
    in [
      (bind "${mainMod} + CTRL + ${key}" "hl.dsp.focus({ workspace = ${ws} })")
      (bind "${mainMod} + SHIFT + ${key}" "hl.dsp.window.move({ workspace = ${ws}, follow = true })")
    ]) (lib.range 1 10);
  mediaBinds = [
    { key = "XF86AudioRaiseVolume"; command = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"; }
    { key = "XF86AudioLowerVolume"; command = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"; }
    { key = "XF86AudioMute"; command = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; }
    { key = "XF86AudioMicMute"; command = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"; }
    { key = "XF86MonBrightnessUp"; command = "brightnessctl s 10%+"; }
    { key = "XF86MonBrightnessDown"; command = "brightnessctl s 10%-"; }
  ];
  playerBinds = [
    { key = "XF86AudioNext"; command = "playerctl next"; }
    { key = "XF86AudioPause"; command = "playerctl play-pause"; }
    { key = "XF86AudioPlay"; command = "playerctl play-pause"; }
    { key = "XF86AudioPrev"; command = "playerctl previous"; }
  ];
in
{
  wayland.windowManager.hyprland = {
    configType = "lua";
    # Home Manager emits calls in prefix order; curves must precede animations.
    importantPrefixes = [ "config" "env" "curve" ];
    settings = {
      monitor = [
        (monitor "DP-3" "1920x1080@144" "0x1080") # Left
        (monitor "DP-1" "1920x1080@144" "1920x1080") # Right
        (monitor "DP-4" "1920x1080@60" "-1920x1080") # TV thru hub
        (monitor "HDMI-A-1" "1920x1080@60" "-1920x1080") # TV thru graphics card
        (monitor "" "preferred" "auto")
      ];

      on = args [ "hyprland.start" (mkLuaInline ''
        function()
          ${lib.concatMapStringsSep "\n  " (command: "hl.exec_cmd(${toLua command})") startupCommands}
        end
      '') ];

      env = [
        (args [ "XCURSOR_SIZE" "24" ])
        (args [ "HYPRCURSOR_SIZE" "24" ])
        (args [ "QT_QPA_PLATFORMTHEME" "qt6ct" ])
        (args [ "QT_QPA_PLATFORM" "wayland;xcb" ])
        (args [ "TZDIR" "/etc/zoneinfo" ])
      ];

      config = {
        general = {
          gaps_in = 2;
          gaps_out = { top = 2; right = 3; bottom = 3; left = 3; };
          border_size = 1;
          col = {
            active_border = { colors = [ "rgba(4e71b9ee)" "rgba(7ebae4ee)" ]; angle = 45; };
            inactive_border = "rgba(595959aa)";
          };
          resize_on_border = false;
          allow_tearing = false;
          layout = "dwindle";
        };

        decoration = {
          rounding = 5;
          active_opacity = 1.0;
          inactive_opacity = 1.0;
          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
          };
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
            vibrancy = 0.1696;
          };
        };

        animations.enabled = true;
        dwindle.preserve_split = true;
        master.new_status = "master";
        misc = {
          # The previous value 3 is outside the documented range (-1 to 2).
          force_default_wallpaper = -1;
          disable_hyprland_logo = false;
        };
        input = {
          kb_layout = "us";
          kb_model = "pc104";
          numlock_by_default = true;
          accel_profile = "flat";
          follow_mouse = 2;
          sensitivity = 0;
          touchpad.natural_scroll = false;
        };
      };

      curve = [
        (bezier "easeOutQuint" 0.23 1 0.32 1)
        (bezier "easeInOutCubic" 0.65 0.05 0.36 1)
        (bezier "linear" 0 0 1 1)
        (bezier "almostLinear" 0.5 0.5 0.75 1.0)
        (bezier "quick" 0.15 0 0.1 1)
      ];
      animation = [
        (animation "global" 10 "default" null)
        (animation "border" 5.39 "easeOutQuint" null)
        (animation "windows" 4.79 "easeOutQuint" null)
        (animation "windowsIn" 4.1 "easeOutQuint" "popin 87%")
        (animation "windowsOut" 1.49 "linear" "popin 87%")
        (animation "fadeIn" 1.73 "almostLinear" null)
        (animation "fadeOut" 1.46 "almostLinear" null)
        (animation "fade" 3.03 "quick" null)
        (animation "layers" 3.81 "easeOutQuint" null)
        (animation "layersIn" 4 "easeOutQuint" "fade")
        (animation "layersOut" 1.5 "linear" "fade")
        (animation "fadeLayersIn" 1.79 "almostLinear" null)
        (animation "fadeLayersOut" 1.39 "almostLinear" null)
        (animation "workspaces" 1.94 "almostLinear" "fade")
        (animation "workspacesIn" 1.21 "almostLinear" "fade")
        (animation "workspacesOut" 1.94 "almostLinear" "fade")
      ];

      workspace_rule = [
        { workspace = "1"; monitor = "DP-3"; }
        { workspace = "2"; monitor = "DP-1"; }
      ];

      bind = [
        (bind "${mainMod} + Q" (exec terminal))
        (bind "CTRL + ALT + T" (exec terminal))
        (bind "${mainMod} + C" "hl.dsp.window.close()")
        (bind "${mainMod} + M" "hl.dsp.exit()")
        (bind "${mainMod} + E" (exec fileManager))
        (bind "${mainMod} + V" "hl.dsp.window.float({ action = \"toggle\" })")
        (bind "${mainMod} + R" (exec menu))
        (bind "${mainMod} + P" "hl.dsp.window.pseudo()")
        (bind "${mainMod} + J" ''hl.dsp.layout("togglesplit")'')
        (bind "${mainMod} + left" ''hl.dsp.focus({ direction = "left" })'')
        (bind "${mainMod} + right" ''hl.dsp.focus({ direction = "right" })'')
        (bind "${mainMod} + up" ''hl.dsp.focus({ direction = "up" })'')
        (bind "${mainMod} + down" ''hl.dsp.focus({ direction = "down" })'')
      ] ++ workspaceBinds ++ [
        (bind "${mainMod} + S" ''hl.dsp.workspace.toggle_special("magic")'')
        (bind "${mainMod} + SHIFT + S" ''hl.dsp.window.move({ workspace = "special:magic" })'')
        (bind "${mainMod} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
        (bind "${mainMod} + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')
        (bind "Print" (exec "flameshot screen --number $(hyprctl -j monitors | jq -r '.[] | select(.focused) | .id') --edit"))
        (bind "SHIFT + Print" (exec "grim - | wl-copy"))
        (bind "${mainMod} + 1" (exec "firefox-devedition"))
        (bind "${mainMod} + 2" (exec "firefox-devedition"))
        (bind "${mainMod} + F" ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'')
        (bind "${mainMod} + L" (exec "hyprlock"))
        (bind "${mainMod} + 5" (exec "obsidian"))
        (bind "${mainMod} + 6" (exec "code"))
        (bind "XF86Tools" (exec secrets.lightsCurl))
        (bind "XF86Launch5" (exec secrets.tvCurl))
        (bind "XF86Launch6" (exec "openrgb -p Dark"))
        (bind "XF86Launch7" (exec "openrgb -p Dokibird"))
        (bind "${mainMod} + A" (exec "pavucontrol"))
        (bindWith "${mainMod} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
        (bindWith "${mainMod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
      ] ++ map (entry: bindWith entry.key (exec entry.command) {
        locked = true;
        repeating = true;
      }) mediaBinds ++ map (entry: bindWith entry.key (exec entry.command) {
        locked = true;
      }) playerBinds;

      window_rule = [
        { match.class = ".*"; suppress_event = "maximize"; }
        {
          match = {
            class = "^$";
            title = "^$";
            xwayland = true;
            float = true;
            fullscreen = false;
            pin = false;
          };
          no_focus = true;
        }
        {
          name = "flameshot-general";
          match.initial_title = "^flameshot(-pin)?$";
          no_anim = true;
          pin = true;
          float = true;
          decorate = false;
          no_blur = true;
          no_shadow = true;
        }
        {
          name = "flameshot-main";
          match.initial_title = "^flameshot$";
          float = true;
          pin = true;
          size = [ "monitor_w" "monitor_h" ];
          move = [ 0 0 ];
          no_anim = true;
          decorate = false;
          no_blur = true;
          no_shadow = true;
          suppress_event = "fullscreen";
        }
        {
          name = "flameshot-pin";
          match.initial_title = "^flameshot-pin$";
          move = [ "(cursor_x-(window_w*0.5))" "(cursor_y-(window_h*0.5))" ];
        }
      ];

      device = {
        name = "sony-interactive-entertainment-dualsense-wireless-controller-touchpad";
        enabled = false;
      };
    };
  };
}
