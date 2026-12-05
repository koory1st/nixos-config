{ dms, pkgs, lib, ... }:
let
  # 构建时用国内 Go 模块代理，避免直连 proxy.golang.org 超时。
  # 注意：buildGoModule 的 goModules 会通过 impureEnvVars 用构建进程环境
  # 覆盖 env.GOPROXY（导致回退到 proxy.golang.org），所以还要用
  # overrideModAttrs 把 GOPROXY 从 impureEnvVars 里拿掉。
  dms-shell = (dms.lib.mkDmsShell pkgs).overrideAttrs (old: {
    env = (old.env or { }) // {
      GOPROXY = "https://goproxy.cn,direct";
    };
    passthru = (old.passthru or { }) // {
      overrideModAttrs = finalAttrs: previousAttrs: {
        impureEnvVars = lib.remove "GOPROXY" (previousAttrs.impureEnvVars or [ ]);
      };
    };
  });
in
{
  imports = [
    dms.homeModules.dank-material-shell
    dms.homeModules.niri
  ];

  programs.dank-material-shell = {
    enable = true;
    package = dms-shell;

    # 保留现有的主题与控制中心布局，并声明空闲、锁屏和睡眠策略。
    # 注意：由 Home Manager 管理后，DMS 设置界面为只读；修改后运行 hms。
    settings = {
      configVersion = 42;
      currentThemeName = "monochrome";
      dmsWindowsFloatingSeeded = [ "niri" ];

      controlCenterWidgets = [
        { id = "user"; enabled = true; w = 5; h = 1; }
        { id = "settings"; enabled = true; w = 1; h = 1; small = true; }
        { id = "lock"; enabled = true; w = 1; h = 1; small = true; }
        { id = "power"; enabled = true; w = 1; h = 1; small = true; }
        { id = "brightnessSlider"; enabled = true; w = 4; h = 1; small = true; }
        { id = "volumeSlider"; enabled = true; w = 4; h = 1; small = true; }
        { id = "wifi"; enabled = true; w = 4; h = 1; }
        { id = "bluetooth"; enabled = true; w = 4; h = 1; }
        { id = "audioOutput"; enabled = true; w = 4; h = 1; }
        { id = "audioInput"; enabled = true; w = 4; h = 1; }
        { id = "darkMode"; enabled = true; w = 2; h = 1; }
        { id = "nightMode"; enabled = true; w = 2; h = 1; }
        { id = "doNotDisturb"; enabled = true; w = 2; h = 1; }
        { id = "idleInhibitor"; enabled = true; w = 2; h = 1; }
        { id = "battery"; enabled = true; w = 4; h = 1; }
        { id = "diskUsage"; enabled = true; w = 4; h = 1; mountPath = "/"; }
        { id = "runningApps"; enabled = true; w = 7; h = 1; small = true; }
        { id = "edit"; enabled = true; w = 1; h = 1; small = true; }
      ];

      # 空闲 5 分钟进入锁屏（锁屏界面同时作为屏保），锁屏 1 分钟后熄屏。
      acLockTimeout = 300;
      batteryLockTimeout = 300;
      acPostLockMonitorTimeout = 60;
      batteryPostLockMonitorTimeout = 60;
      fadeToLockEnabled = true;
      fadeToLockGracePeriod = 5;

      # 接通电源：空闲 30 分钟挂起。
      # 使用电池：空闲 15 分钟挂起，再按 systemd-sleep 的配置于 30 分钟后休眠。
      acSuspendTimeout = 1800;
      acSuspendBehavior = 0;       # Suspend
      batterySuspendTimeout = 900;
      batterySuspendBehavior = 2;  # SuspendThenHibernate

      # 包括手动挂起、合盖挂起在内，睡眠前先确保会话已锁定。
      lockBeforeSuspend = true;
    };

    # niri 启动时自动拉起 DMS
    niri.enableSpawn = true;
    niri.includes.override = false;
    # 不启用 enableKeybinds：它会覆盖 ~/.config/niri/config.kdl，
    # 与 machines/laptop.nix 里已有的自定义键位冲突。
    # 需要 DMS 预设键位时再手动打开，或参考 Keybinds & IPC 文档自行配置。
  };
}
