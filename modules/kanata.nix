{ ... }:
{
  services.kanata = {
    enable = true;
    keyboards.hrm = {
      configFile = ./kanata/homerow.kbd;
      port = 7070;
    };
  };
}
