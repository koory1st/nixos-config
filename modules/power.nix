{ ... }:
{
  boot.resumeDevice = "/dev/disk/by-uuid/d9b027b3-6e6b-48ab-8b7f-02bd68b6a484";

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30min";
  };

  services.tlp.enable = true;
}
