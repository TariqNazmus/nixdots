{ ... }:

{
  # Keep unused GeForce 940MX disabled on headless node
  boot.blacklistedKernelModules = [
    "nouveau"
    "nvidia"
    "nvidia_drm"
    "nvidia_modeset"
  ];
  # Force-disable the flickering internal laptop display so lid can stay open for airflow
  boot.kernelParams = [
    "video=eDP-1:d"
  ];
}
