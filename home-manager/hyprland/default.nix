{ config, pkgs, ... }:

{

  wayland.windowManager.hyprland = {
    enable = true;
    # 显式指定，避免将来 stateVersion 或模块默认值变化导致生成 .conf
    configType = "lua";
    xwayland.enable = false;

    # 原 ~/.config/hypr/hyprland.lua 的完整内容。里面用了 for 循环、局部变量、
    # hl.on 回调、window_rule 返回的 handle 等命令式 Lua 写法，无法无损地表达成
    # settings 属性集，因此用 extraConfig 原样追加到 HM 生成的文件末尾。
    extraConfig = builtins.readFile ./hyprland.lua;
  };

  # HM 第一次接管 ~/.config/hypr/hyprland.lua 时，该文件还是 Hyprland 自动生成
  # 的旧文件，不加 force 会报 "Existing file ... would be clobbered" 激活失败。
  # xdg.configFile."hypr/hyprland.lua".force = true;

  services.hyprlauncher.enable = true;

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
      };

      background = {
        path = "/home/elzh/dotfiles/wallpaper/wall0.png"; # supports png, jpg, webp (no animations, though)
        color = "rgba(25, 20, 20, 1.0)";

        # all these options are taken from hyprland, see https://wiki.hyprland.org/Configuring/Variables/#blur for explanations
        blur_passes = 0;   # 0 disables blurring
        blur_size = 7;
        noise = 0.0117;
        contrast = 0.8916;
        brightness = 0.8172;
        vibrancy = 0.1696;
        vibrancy_darkness = 0.0;
      };


      input-field = {
          size = "200, 50";
          outline_thickness = 3;
          dots_size = 0.33; # Scale of input-field height, 0.2 - 0.8
          dots_spacing = 0.15; # Scale of dots' absolute size, 0.0 - 1.0
          dots_center = true;
          dots_rounding = -1; # -1 default circle, -2 follow input-field rounding
          outer_color = "rgb(151515)";
          inner_color = "rgb(FFFFFF)";
          font_color = "rgb(10, 10, 10)";
          fade_on_empty = true;
          fade_timeout = 1000; # Milliseconds before fade_on_empty is triggered.
          placeholder_text = "<i>Input Password...</i>"; # Text rendered in the input box when it's empty.
          hide_input = false;
          rounding = -1; # -1 means complete rounding (circle/oval)
          check_color = "rgb(204, 136, 34)";
          fail_color = "rgb(204, 34, 34)"; # if authentication failed, changes outer_color and fail message color
          fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>"; # can be set to empty
          capslock_color = -1;
          numlock_color = -1;
          bothlock_color = -1; # when both locks are active. -1 means don't change outer color (same for above)
          invert_numlock = false; # change color if numlock is off
          swap_font_color = false; # see below
          position = "0, -20";
          halign = "center";
          valign = "center";
      };

      label = [
          {
              text = ''cmd[update:1000] echo "$TIME"'';
              color = "rgba(200, 200, 200, 1.0)";
              font_size = 55;
              font_family = "Fira Semibold";
              position = "-100, 20";
              halign = "right";
              valign = "bottom";
              shadow_passes = 5;
              shadow_size = 10;
          }

          {
              text = "$USER";
              color = "rgba(200, 200, 200, 1.0)";
              font_size = 20;
              font_family = "Fira Semibold";
              position = "-100, 160";
              halign = "right";
              valign = "bottom";
              shadow_passes = 5;
              shadow_size = 10;
          }
      ];
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # logind 的 Lock 信号（loginctl lock-session）触发：先关 piuma，再拉起 hyprlock
        lock_cmd = "pkill -x piuma; pidof hyprlock || hyprlock";
        # 合成器真正锁屏/解锁时触发（hyprland-lock-notification-v1），
        # 覆盖手动执行 hyprlock 等非 logind 路径；解锁后重新拉起 piuma
        on_lock_cmd = "pkill -x piuma";
        on_unlock_cmd = "hyprctl dispatch 'hl.dsp.exec_cmd(\"piuma\")'";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
      };

# listener {
#     timeout = 200					  # 2.5min.
#     on-timeout = light -O && light -S 5		  # set monitor backlight to minimum, avoid 0 on OLED monitor.
#     on-resume = light -I				  # monitor backlight restore.
# }

      listener = [
        {
          timeout = 600;
          on-timeout = "loginctl lock-session";
        }

        {
          timeout = 700;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        }

        {
          timeout = 1800;
          on-timeout = "systemctl suspend";    # suspend pc
        }
      ];
    };
  };

  home.packages = with pkgs; [
    piuma
  ];

}
