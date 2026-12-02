{ ... }:
{
  networking.hostName = "laptop";
  networking.networkmanager.enable = true;

  # 路由器（192.168.31.1）的 DNS 经常假死，导致 hms/nrs 全部超时。
  # 把公共 DNS 插到 DHCP 下发的前面，保证解析不依赖路由器。
  networking.networkmanager.insertNameservers = [
    "223.5.5.5"   # 阿里 DNS
    "119.29.29.29" # 腾讯 DNSPod
  ];
}

