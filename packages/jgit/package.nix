{ python3Packages }:

python3Packages.buildPythonApplication {
  pname = "jgit";
  version = "1.0";
  format = "pyproject";

  src = ./.;
  nativeBuildInputs = [
    python3Packages.setuptools
    python3Packages.pytestCheckHook
    python3Packages.pyprojectVersionPatchHook
  ];
}
