{ ... }:
{
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "laptop";
        "netbios name" = "laptop";
        "passdb backend" = "tdbsam";
        "map to guest" = "Bad User";
      };
      share = {
        path = "/home/levy/share";
        comment = "Share";
        "read only" = "no";
        "browseable" = "yes";
        "guest ok" = "no";
        "valid users" = "levy";
        "force user" = "levy";
        "force group" = "users";
        "create mask" = "0664";
        "directory mask" = "0775";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
