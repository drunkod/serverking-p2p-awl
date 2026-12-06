{ pkgs, ... }:
let
  release = pkgs.fetchurl {
    url = "https://github.com/anywherelan/awl/releases/download/v0.21.0/awl-linux-amd64-v0.21.0.tar.gz";
    sha256 = "be0b0043fc1b0dbf69b5fae9a1c994323aa85f2fe1a5c3a91112d8846e5d4275";
  };
  binary = pkgs.runCommand "awl-0.21.0" {} ''
    tar xzf ${release}
    mkdir -p $out/bin
    install -m755 awl $out/bin/awl
  '';
in {
  environment.systemPackages = [ binary pkgs.iptables pkgs.iproute2 pkgs.jq pkgs.curl ];
  boot.kernelModules = [ "tun" ];
  systemd.services.awl = {
    description = "Anywherelan private mesh";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.iptables pkgs.iproute2 ];
    environment.AWL_DATA_DIR = "/var/lib/anywherelan";
    serviceConfig = {
      StateDirectory = "anywherelan";
      StateDirectoryMode = "0700";
      WorkingDirectory = "/var/lib/anywherelan";
      ExecStart = "${binary}/bin/awl";
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
      LimitNOFILE = 4000;
    };
  };
}
