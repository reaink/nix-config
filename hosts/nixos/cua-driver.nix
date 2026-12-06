{ pkgs, ... }:

let
  cuaDriver = pkgs.callPackage ../../pkgs/cua-driver.nix { };
in
{
  environment.systemPackages = [
    cuaDriver
    pkgs.imagemagick
    pkgs.at-spi2-core
  ];

  services.dbus.enable = true;
  environment.variables.CUA_DRIVER_BIN = "${cuaDriver}/bin/cua-driver";
}
