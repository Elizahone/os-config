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

  home.packages = with pkgs; [
    piuma
  ];

}
