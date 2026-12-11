{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    # macOS-specific configuration
    # Currently minimal - can be expanded with macOS-specific packages and settings

    # home-manager 25.11 switched macOS app handling from linkApps (symlinks) to
    # copyApps (real copies, so Spotlight indexes them). Its activation check does
    # `tccutil reset SystemPolicyAppBundles` then immediately re-tests App Management
    # permission — the reset revokes the just-granted permission, so every rebuild
    # fails this race. Disable the self-defeating check; copyApps' rsync still works
    # because the terminal running rebuild already holds App Management permission.
    targets.darwin.copyApps.enableChecks = false;

    home.sessionVariables = {
      ANDROID_HOME = "$HOME/Library/Android/sdk";
      NDK_HOME = "$HOME/Library/Android/sdk/ndk/27.0.12077973";
      CC = "/usr/bin/cc";
      CXX = "/usr/bin/c++";
      CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER = "/usr/bin/cc";
    };

    # macOS-specific packages (can be added as needed)
    home.packages = with pkgs; [
      (callPackage ../../pkgs/ego-lite.nix { })
      (callPackage ../../pkgs/cua-driver.nix { })
      (callPackage ../../pkgs/zcode-desktop.nix { })
      (callPackage ../../pkgs/zcode-cli.nix { })
      pokemon-colorscripts-mac
      coreutils
      cocoapods # Flutter iOS builds (Xcode itself comes from the App Store)
      # Docker via Colima (open-source Docker Desktop alternative)
      colima
      docker
      docker-compose
      docker-credential-helpers
      vercel
      ipatool
      # Cloudflare Tunnel client (locally-managed tunnel)
      cloudflared
    ];

    home.file.".docker/config.json".text = builtins.toJSON {
      auths = { };
      credsStore = "osxkeychain";
      currentContext = "colima";
    };

    # Auto-start Colima as a launchd user agent
    launchd.agents.colima = {
      enable = true;
      config = {
        ProgramArguments = [
          "${pkgs.colima}/bin/colima"
          "start"
          "--foreground"
        ];
        RunAtLoad = true;
        KeepAlive = true;
        StandardOutPath = "/tmp/colima.log";
        StandardErrorPath = "/tmp/colima.error.log";
      };
    };

    # Auto-start the Cloudflare Tunnel as a launchd user agent.
    # The tunnel is locally-managed: the config file (tunnel UUID, credentials-file
    # and ingress rules) lives outside the nix store so no secret is world-readable.
    launchd.agents.cloudflared = {
      enable = true;
      config = {
        ProgramArguments = [
          "${pkgs.cloudflared}/bin/cloudflared"
          "tunnel"
          "--config"
          "/Users/rea/.cloudflared/config.yml"
          "run"
        ];
        RunAtLoad = true;
        KeepAlive = true;
        StandardOutPath = "/tmp/cloudflared.log";
        StandardErrorPath = "/tmp/cloudflared.error.log";
      };
    };

    # macOS-specific Zsh aliases (override common.nix aliases)
    programs.zsh.shellAliases = {
      # macOS-specific (no sudo)
      rebuild = "sudo darwin-rebuild switch --flake ~/nix-config\\#mac";
      rebuild-bin = "sudo darwin-rebuild switch --flake ~/nix-config\\#mac --use-substitutes --max-jobs 0 --option substituters 'https://mirrors.cernet.edu.cn/nix-channels/store?priority=10 https://mirrors.ustc.edu.cn/nix-channels/store?priority=20 https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=30 https://cache.nixos.org?priority=40 https://nix-community.cachix.org?priority=50'";
      test = "sudo darwin-rebuild check --flake ~/nix-config\\#mac";
      gc = "sudo nix-collect-garbage";
      gcold = "sudo nix-collect-garbage --delete-older-than 30d";
      gcall = "sudo nix-collect-garbage -d";
      optimize = "sudo nix-store --optimize";
      clean = "sudo nix-collect-garbage -d && sudo nix-store --optimize";
      list-gens = "nix-env --list-generations --profile /nix/var/nix/profiles/system";
    };

    programs.zsh.initContent = ''
      llama-start() {
        if [[ -f /tmp/llama-server.pid ]] && kill -0 "$(cat /tmp/llama-server.pid)" 2>/dev/null; then
          echo "llama-server already running (PID $(cat /tmp/llama-server.pid))"
          return
        fi
        llama-server --host 0.0.0.0 --port 11110 -ngl 99 --flash-attn on --no-webui --models-dir ~/.llama-models "$@" &
        echo $! > /tmp/llama-server.pid
        disown
        echo "llama-server started in background (PID $!)"
      }
      llama-stop() {
        if [[ -f /tmp/llama-server.pid ]]; then
          kill "$(cat /tmp/llama-server.pid)" && rm /tmp/llama-server.pid && echo 'llama-server stopped'
        else
          pkill -f 'llama-server --port 11110' && echo 'llama-server stopped'
        fi
      }
      llama-status() {
        if [[ -f /tmp/llama-server.pid ]] && kill -0 "$(cat /tmp/llama-server.pid)" 2>/dev/null; then
          echo "llama-server running (PID $(cat /tmp/llama-server.pid))"
        else
          echo 'llama-server not running'
        fi
      }
      llama-ls() {
        ls -lh ~/.llama-models/*.gguf 2>/dev/null || echo 'No models found in ~/.llama-models'
      }
      llama-download-models() {
        mkdir -p ~/.llama-models
        echo "==> Qwen3-Coder-30B-A3B Q4_K_M (coder, ~18.6GB)"
        hf download unsloth/Qwen3-Coder-30B-A3B-Instruct-GGUF Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf --local-dir ~/.llama-models
        echo "==> Qwen3-8B Q8_0 (chat, ~8.7GB)"
        hf download Qwen/Qwen3-8B-GGUF Qwen3-8B-Q8_0.gguf --local-dir ~/.llama-models
        echo "Done. Models in ~/.llama-models"
      }
    '';
  };
}
