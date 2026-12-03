# Run Ollama on the Intel GPU through Vulkan.
{ pkgs, utils, ... }:

let
  renderAlias = "/dev/dri/ollama-render";
  renderDevice = "${utils.escapeSystemdPath renderAlias}.device";
in
{
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="renderD*", ATTRS{vendor}=="0x8086", ATTRS{boot_vga}=="1", TAG+="systemd", ENV{SYSTEMD_ALIAS}+="${renderAlias}"
  '';

  # Wait for the Intel render node before probing GPUs.
  systemd.services.ollama = {
    requires = [ renderDevice ];
    after = [ renderDevice ];
  };

  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    environmentVariables = {
      OLLAMA_VULKAN = "1";
      OLLAMA_IGPU_ENABLE = "1";
      OLLAMA_CONTEXT_LENGTH = "32560";
    };
  };
}
