{
  pkgs,
  python3Packages,
  makeWrapper,
  lib,
}:

let
  jvol =
    with python3Packages;
    buildPythonApplication {
      pname = "jvol";
      version = "1.0";
      format = "pyproject";

      nativeBuildInputs = [
        setuptools
        pyprojectVersionPatchHook
      ];
      src = ./.;
    };
in
pkgs.symlinkJoin {
  name = "jvol";
  paths = [ jvol ];
  buildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/jvol \
      --prefix PATH : ${
        lib.makeBinPath [
          pkgs.pamixer
          pkgs.libnotify
        ]
      }
  '';
}
