{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vm-curator
    qemu
    passt
    swtpm
    virt-viewer
  ];
}
