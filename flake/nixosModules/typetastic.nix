{self, ...}: {
  flake.nixosModules.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.services.typetastic;
  in {
    options.services.typetastic = {
      enable = lib.mkEnableOption "Typetastic typing adventure";
      hostName = lib.mkOption {
        type = lib.types.str;
        default = "typetastic.local";
        description = "Nginx virtual host name.";
      };
      package = lib.mkOption {
        type = lib.types.package;
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.frontend;
        description = "Built Typetastic static frontend.";
      };
    };
    config = lib.mkIf cfg.enable {
      services.nginx.enable = true;
      services.nginx.virtualHosts.${cfg.hostName} = {
        root = cfg.package;
        locations."/".tryFiles = "$uri $uri/ =404";
      };
    };
  };
}
