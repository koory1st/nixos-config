{ pkgs, ... }:
{
  # Dux Files 通过 GVFS 的 MTP volume monitor 发现并挂载 Android 设备。
  # 此模块也会启用 UDisks2，并安装 libmtp 的 udev 规则。
  services.gvfs.enable = true;

  # systemd 258+ 会通过 uaccess 自动给当前登录用户开放 USB 调试权限。
  environment.systemPackages = with pkgs; [
    android-tools         # adb / fastboot，用于调试、安装应用和传输文件
    android-file-transfer # 通过 MTP 浏览、复制和删除手机文件
    scrcpy                # 在笔记本上显示并操作 Android 屏幕
  ];
}
