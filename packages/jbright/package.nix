{
  lib,
  symlinkJoin,
  makeWrapper,
  python3Packages,
  brightnessctl,
  libnotify,
}:

let
  jbright =
    with python3Packages;
    buildPythonApplication {
      pname = "jbright";
      version = "1.0";
      format = "pyproject";

      nativeBuildInputs = [
        setuptools
        pyprojectVersionPatchHook
      ];
      src = ./.;
    };
in
symlinkJoin {
  name = "jbright";
  paths = [ jbright ];
  buildInputs = [ makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/jbright \
      --prefix PATH : ${
        lib.makeBinPath [
          brightnessctl
          libnotify
        ]
      }
  '';
}
