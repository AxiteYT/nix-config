{
  wayland.windowManager.hyprland.extraLuaFiles = {
    "00-monitors" = ''
      -- See https://wiki.hypr.land/configuring/core/monitors/
      hl.monitor({ output = "DP-1", mode = "2560x1440@240", position = "0x0", scale = 1, cm = "srgb" })
      hl.monitor({ output = "DP-2", mode = "2560x1440@60", position = "-2560x30", scale = 1 })
      hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@60", position = "2560x-400", scale = 1, transform = 3 })
    '';
    "20-autostart" = ''
      --[[
        AUTOSTART
      ]]

      -- See https://wiki.hypr.land/configuring/core/autostart/
      hl.on("hyprland.start", function()
          hl.exec_cmd("obs --disable-shutdown-check --startreplaybuffer")
          hl.exec_cmd("streamcontroller -b")
          hl.exec_cmd("waybar")
          hl.exec_cmd("steam")
          hl.exec_cmd("discord-phoenix")
      end)
    '';
  };
}
