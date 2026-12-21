# Power management, sleep, and logind behavior.
{ ... }:

{
  # --- CPU and power daemons ---
  powerManagement = {
    enable = true;
  };
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # --- Lid and idle actions ---
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchDocked = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "2min";
  };
}
