{ ... }:
{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];
  services.fail2ban.enable = true;
}

