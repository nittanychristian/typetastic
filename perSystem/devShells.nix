{
  perSystem = {
    config,
    pkgs,
    ...
  }: {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [elmPackages.elm elmPackages.elm-format elmPackages.elm-live elmPackages.elm-test elm2nix just nodejs config.treefmt.build.wrapper];
      FONTCONFIG_FILE = pkgs.makeFontsConf {fontDirectories = [pkgs.dejavu_fonts];};
      PLAYWRIGHT_MODULE = "${pkgs.playwright-test}/lib/node_modules/@playwright/test/index.mjs";
      PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
      PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
    };
  };
}
