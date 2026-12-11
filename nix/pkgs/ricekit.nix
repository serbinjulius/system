{ lib, buildPythonPackage, fetchPypi, setuptools, textual }:

buildPythonPackage rec {
  pname = "ricekit";
  version = "0.3.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-QZ07pHAIPMaL2t2J5tgTjH9CBnx0tCqskDhClmfk8eY=";
  };

  build-system = [ setuptools ];
  dependencies = [ textual ];
}