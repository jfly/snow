{
  pkgs,
  python3Packages,
}:

python3Packages.buildPythonApplication {
  pname = "snowcrypt";
  version = "0.2.2-0";
  pyproject = true;

  # Repo doesn't currently have any tests.
  doCheck = false;

  build-system = [ python3Packages.setuptools ];

  propagatedBuildInputs = [
    python3Packages.pycryptodome
  ];

  src = pkgs.fetchFromGitHub {
    owner = "snowskeleton";
    repo = "snowcrypt";
    tag = "v0.2.2";
    hash = "sha256-XnGSFcCKnp9XUFlQBP72NMeq7lJ/c2L7AD0RWkdCEsE=";
  };
}
