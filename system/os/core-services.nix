{ ... }:

{
  security = {
    rtkit.enable = true;
    polkit.enable = true;
    pam.services.su.requireWheel = true;
    polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (subject.user == "rai") {
          return polkit.Result.NO;
        }
        return polkit.Result.NOT_HANDLED;
      });
    '';

  };

  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "200M";
    SystemMaxFileSize = "25M";
    MaxRetentionSec = "2week";
  };

  services.speechd.enable = false;

  environment.defaultPackages = [ ];

  documentation = {
    doc.enable = false;
    info.enable = false;
  };
}
