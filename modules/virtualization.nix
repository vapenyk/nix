# Install tools for running and managing QEMU guests.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    passt
    qemu
    swtpm
    virt-viewer
    vm-curator
  ];
}
