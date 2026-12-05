{
  perSystem = {
    lib,
    pkgs,
    ...
  }: let
    frontend = pkgs.stdenv.mkDerivation {
      pname = "typetastic-frontend";
      version = "0.1.0";
      src = lib.fileset.toSource {
        root = ./..;
        fileset = lib.fileset.unions [../elm.json ../elm-packages.nix ../registry.dat ../src];
      };
      nativeBuildInputs = [pkgs.elmPackages.elm];
      configurePhase = pkgs.elmPackages.fetchElmDeps {
        elmPackages = import ../elm-packages.nix;
        elmVersion = "0.19.1";
        registryDat = ../registry.dat;
      };
      buildPhase = ''
        runHook preBuild
        mkdir -p $out
        elm make src/Main.elm --optimize --output=$out/elm.js
        cp src/index.html src/bridge.js src/style.css $out/
        cp -r src/assets $out/assets
        runHook postBuild
      '';
      installPhase = "true";
    };
  in {
    packages = {
      default = frontend;
      inherit frontend;
    };
    checks.elmApp = frontend;
  };
}
