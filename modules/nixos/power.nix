# Power management, sleep, and logind behavior.
{ ... }:

{
  # --- CPU and power daemons ---
  powerManagement = {
    enable = true;
    cpuFreqGovernor = "powersave";
  };
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # --- Lid and idle actions ---
  services.logind.settings.Login = {
    HandleLidSwitch = "hibernate";
    HandleLidSwitchDocked = "hibernate";
    HandleLidSwitchExternalPower = "hibernate";
    IdleAction = "hibernate";
    IdleActionSec = "5min";
  };

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "5min";
  };
}
