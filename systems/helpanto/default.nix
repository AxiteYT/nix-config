{ self, ... }:
{
  imports = [ (self + /modules/openclaw) ];

  networking = {
    hostName = "helpanto";
    interfaces.ens18.ipv4.addresses = [
      {
        address = "10.10.30.150";
        prefixLength = 24;
      }
    ];
  };

  system.stateVersion = "26.11";
}
