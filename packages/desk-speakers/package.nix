{ python3Packages }:

python3Packages.buildPythonApplication {
  pname = "desk-speakers";
  version = "1.0";
  format = "pyproject";

  src = ./.;
  nativeBuildInputs = [
    python3Packages.setuptools
    python3Packages.pyprojectVersionPatchHook
  ];
  propagatedBuildInputs = [
    python3Packages.pulsectl
    python3Packages.dbus-python
  ];
}
