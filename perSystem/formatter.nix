{
  perSystem = {
    config,
    lib,
    ...
  }: {
    treefmt = {
      projectRootFile = "flake.nix";
      programs.alejandra.enable = true;
      programs.elm-format.enable = true;
      programs.prettier.enable = true;
      settings.formatter.prettier.includes = lib.mkForce ["*.css" "*.js" "*.mjs" "elm.json" "package.json"];
      settings.global.excludes = ["*.lock" "registry.dat" "elm-stuff/**" "src/elm.js" "tests/elm-tests.js"];
    };
    formatter = config.treefmt.build.wrapper;
  };
}
