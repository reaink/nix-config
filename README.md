# Unified NixOS & nix-darwin Configuration

Personal configuration管理 NixOS（桌面）和 macOS（笔记本），共享开发环境和工具链。

## 特性

- **统一管理**: 单一 flake 管理 Linux 和 macOS 系统配置
- **模块化架构**: 按主机、共享模块、用户配置分层组织
- **跨平台 Home Manager**: 80% 配置共享，平台差异隔离
- **桌面环境**: KDE Plasma 6 with Wayland（NixOS）
- **密钥管理**: sops-nix with age 加密（NixOS）
- **开发工具**: Rust、Node.js、Python 完整工具链
- **输入法**: KeyTao（Linux）、Rime 输入法配置（跨平台）

## 快速开始

### NixOS

```bash
# 首次应用配置
sudo nixos-rebuild switch --flake ~/nix-config#nixos

# 测试配置（不切换 boot entry）
sudo nixos-rebuild test --flake ~/nix-config#nixos

# 更新 flake inputs
nix flake update
```

### macOS

```bash
# 首次应用配置
darwin-rebuild switch --flake ~/nix-config#mac

# 检查配置
darwin-rebuild check --flake ~/nix-config#mac
```

### 快捷命令（已配置 Zsh 别名）

```bash
rebuild      # 重新构建并切换系统配置
test         # 测试配置（NixOS）
gc           # 垃圾回收
clean        # 深度清理 + 优化存储
flake-update # 更新 flake 依赖
```

## 项目结构

```
nix-config/
├── flake.nix                 # 统一 flake 入口（NixOS + Darwin）
├── flake.lock                # 依赖版本锁定
│
├── hosts/                    # 主机特定配置
│   ├── nixos/                # NixOS 桌面
│   │   ├── default.nix       # 主机入口
│   │   ├── configuration.nix # 系统配置（硬件、桌面、服务）
│   │   ├── linux-kde.nix     # KDE Plasma 6 桌面
│   │   ├── hardware-configuration.nix
│   │   └── sunshine.nix      # 自定义模块
│   └── mac/                  # macOS 笔记本
│       └── default.nix       # Darwin 系统配置
│
├── modules/                  # 跨平台共享模块
│   ├── nix-settings.nix      # Nix 配置（镜像源、GC、实验性功能）
│   └── locale.nix            # 时区和区域设置
│
├── overlays/                 # 自定义包覆盖层
│   ├── ...                   # darwin/NixOS 构建修复，见 README.md
│   └── README.md             # 覆盖层文档
│
├── home/                     # Home Manager 用户配置
│   └── rea/
│       ├── common.nix        # 跨平台配置（CLI、开发工具、Zsh、Git）
│       ├── linux-home.nix    # Linux 入口（flake 引用）
│       ├── linux.nix         # Linux 通用配置（GTK/Qt 主题、游戏、GUI 应用）
│       ├── kde-home.nix      # KDE Plasma 用户配置
│       ├── darwin-home.nix   # macOS 入口（flake 引用）
│       └── darwin.nix        # macOS 特有（最小配置）
│
├── secrets/                  # SOPS 加密密钥（NixOS）
│   └── secrets.yaml
│
├── update-hashes.sh          # Orca IDE / ZCode 桌面版 / Magpie 版本和校验值更新脚本
│
├── rust-shell.nix            # Rust dev shell
└── tauri-shell.nix           # Tauri dev shell
```

## 开发环境（Dev Shells）

仓库根目录的两个独立 dev shell，不依赖 flake，按需进入：

```bash
nix-shell ~/nix-config/rust-shell.nix    # Rust 工具链（rustc、cargo、clippy、rust-analyzer）
nix-shell ~/nix-config/tauri-shell.nix   # Tauri 2.0 桌面 + Android 开发（含 Android SDK）
```

Tauri shell 进入后：`npm install && npm run tauri dev` 启动桌面开发，`npm run tauri android dev` 连接 Android 设备/模拟器（首次需 `npm run tauri android init`）。

## 配置共享策略

### 完全共享（`modules/` 和 `home/rea/common.nix`）
- Nix 核心设置（镜像源、缓存、GC）
- 开发工具链（Rust、Node.js、Python、CLI 工具）
- 跨平台 GUI（VSCode、Chrome、Telegram）
- Shell 配置（Zsh 插件、别名、工具集成）
- Git 配置

### 自定义包（`overlays/`）
- **Orca IDE** (`pkgs/orca-ide.nix`): 安装 Stably 的 AI 编程客户端，支持 Linux x86_64 和 Apple Silicon Mac
  - 运行 `./update-hashes.sh orca-ide` 或 `update-orca`，自动获取 GitHub 最新稳定版和两平台的 SHA-256
  - `update` 同时更新 flake、Orca IDE、ZCode 桌面版和 Magpie，之后执行 `rebuild` 生效
- **ZCode 桌面版** (`pkgs/zcode-desktop.nix`): 安装 Z.ai 的 AI 编程客户端 ZCode.app，支持 Apple Silicon Mac，位于 `~/Applications/Home Manager Apps/`
  - 运行 `./update-hashes.sh zcode-desktop` 或 `update-zcode`，从官网下载页取最新版本号，并固定 CDN 发行清单（`latest.yml`）里的 SHA-512（无需下载安装包）
- **ZCode CLI** (`pkgs/zcode-cli.nix`): 从 npm 打包社区终端客户端 `zcode-app-cli`，提供 `zcode` 命令（Apple Silicon Mac）。桌面版安装包只带 agent 运行时、不含终端界面，终端里的 `zcode` 由这个包提供
  - 更新：改 `pkgs/zcode-cli/package.json` 和 `pkgs/zcode-cli.nix` 里的版本，在 `pkgs/zcode-cli/` 运行 `npm install --package-lock-only`，再按 Nix 构建报错里的实际值更新 `npmDepsHash`
- **Magpie** (`pkgs/magpie.nix`): 安装 `yetone/magpie`，支持 Linux x86_64 和 Apple Silicon Mac
  - 运行 `./update-hashes.sh magpie` 或 `update-magpie`，自动获取 GitHub 最新稳定版和两平台的 SRI SHA-256
- **KeyTao App**: flake 输入跟随上游 main，`nix flake update --flake ~/nix-config` 更新上游 CI 维护的发行版本，再执行 `rebuild`
- **UU 远程**: macOS 默认关闭 Homebrew 集成。装好 Homebrew 后，可将 `hosts/mac/default.nix` 中的 `homebrew.enable` 设为 `true`，由 nix-darwin 安装官方 `uuremote`。Linux 暂时保留现有非官方包。官方 [Linux 内测说明](https://uuyc.163.com/help/linux_test.html) 标注 Ubuntu GNOME 支持，但公开下载页尚无 Linux 安装包

### 平台隔离
- **NixOS 特有** (`hosts/nixos/` + `home/rea/linux.nix`):
  - 硬件驱动（NVIDIA、AMD 混合显卡）
  - KDE Plasma 6 桌面环境
  - 游戏支持（Steam、Sunshine 串流）
  - 虚拟化（libvirt、Docker）
  - GTK/Qt 主题、Fontconfig

- **macOS 特有** (`hosts/mac/` + `home/rea/darwin.nix`):
  - Nix daemon 配置
  - 未来：Homebrew 集成、macOS 系统设置

## 系统信息

### NixOS 桌面
- **用户**: rea
- **主机名**: nixos
- **架构**: x86_64-linux
- **内核**: Linux latest
- **CPU**: AMD Ryzen 9 9950X（Zen 5，16 核 32 线程）
- **GPU 1**: NVIDIA RTX 4070 Super（discrete，12GB VRAM）
- **GPU 2**: AMD Radeon 890M（integrated，RDNA 3.5，PRIME Sync 模式下由 NVIDIA 主渲染）
- **内存**: 64GB
- **桌面**: KDE Plasma 6 (Wayland)

### macOS 笔记本
- **用户**: rea
- **主机名**: mac
- **架构**: aarch64-darwin (Apple Silicon)
- **芯片**: M4 Pro（16 核 CPU，20 核 GPU），24GB 统一内存

## 密钥管理（NixOS）

使用 [sops-nix](https://github.com/Mic92/sops-nix) 管理 PostgreSQL 密码等敏感信息。

### 关键文件
- `secrets/secrets.yaml` - 加密的密钥文件
- `/home/rea/.config/sops/age/keys.txt` - Age 私钥 ⚠️ **务必备份**

### 编辑密钥
```bash
EDITOR=nvim sops secrets/secrets.yaml
sudo nixos-rebuild switch --flake .#nixos
```

详见 `PASSWORD_MANAGEMENT.md`。

## 添加新主机

1. 在 `hosts/` 下创建新目录（如 `hosts/nixos-laptop/`）
2. 复制 `hosts/nixos/default.nix` 作为模板
3. 修改主机特定配置
4. 在 `flake.nix` 添加新的 `nixosConfigurations` 或 `darwinConfigurations` 条目

## 维护命令

```bash
# 更新系统
rebuild              # 使用别名
# 或完整命令：
sudo nixos-rebuild switch --flake .#nixos      # NixOS
darwin-rebuild switch --flake .#mac           # macOS

# 更新依赖
nix flake update

# 垃圾回收
sudo nix-collect-garbage -d           # NixOS
sudo nix-collect-garbage -d           # macOS

# 存储优化
sudo nix-store --optimize             # NixOS
nix-store --optimize                  # macOS

# 查看历史版本
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system  # NixOS
nix-env --list-generations --profile /nix/var/nix/profiles/system       # macOS

# 回滚系统
sudo nixos-rebuild switch --rollback  # NixOS
darwin-rebuild switch --rollback      # macOS
```

## 故障排查

### NixOS 配置问题
```bash
# 检查 flake 语法
nix flake check

# 试运行（不实际应用）
sudo nixos-rebuild dry-build --flake .#nixos

# 查看详细日志
sudo nixos-rebuild switch --flake .#nixos --show-trace
```

### macOS 首次应用
如果 Darwin 配置首次失败，可能需要：
```bash
# 确保 nix-daemon 已启动
sudo launchctl load -w /Library/LaunchDaemons/org.nixos.nix-daemon.plist

# 检查权限
sudo chown -R $(whoami) /nix/var/nix/profiles/per-user/$(whoami)
```
