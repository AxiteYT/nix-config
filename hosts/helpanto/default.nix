{
  networking = {
    hostName = "helpanto";
    interfaces.ens18.ipv4.addresses = [
      {
        address = "10.10.30.150";
        prefixLength = 24;
      }
    ];
  };

  disko.devices.disk.main.device = "/dev/sda";

  system.stateVersion = "26.11";
}
