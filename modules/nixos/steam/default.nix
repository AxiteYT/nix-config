{ pkgs, lib, ... }:
{
  programs = {
    steam = {
      enable = true;

      package = pkgs.steam.override {
        extraEnv = {
          # Capture the Vulkan frame before MangoHud draws the local overlay.
          OBS_VKCAPTURE = "1";
          MANGOHUD = "1";
          MANGOHUD_CONFIGFILE = "${./MangoHud.conf}";
          VK_ADD_IMPLICIT_LAYER_PATH = lib.makeSearchPath "share/vulkan/implicit_layer.d" [
            pkgs.obs-studio-plugins.obs-vkcapture
            pkgs.mangohud
          ];

          # Increase Mesa's shader cache capacity
          MESA_SHADER_CACHE_MAX_SIZE = "10G";
        };
      };

      protontricks = {
        enable = true;
        # Keep the generated xdg-user-dir fixture POSIX-compatible so the
        # Flatpak test also runs when the builder uses Dash.
        package = lib.makeOverridable (
          args:
          (pkgs.protontricks.override args).overridePythonAttrs (old: {
            preCheck = (old.preCheck or "") + ''
              substituteInPlace tests/conftest.py \
                --replace-fail 'if [[ "$1" == "PICTURES" ]]; then' 'if [ "$1" = "PICTURES" ]; then' \
                --replace-fail 'elif [[ "$1" == "DOWNLOAD" ]]; then' 'elif [ "$1" = "DOWNLOAD" ]; then'
            '';
          })
        ) { };
      };
      gamescopeSession.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
      extraPackages = with pkgs; [
        gamescope
        mangohud
      ];
    };
    gamescope.enable = true;
    gamemode.enable = true;
  };
}
