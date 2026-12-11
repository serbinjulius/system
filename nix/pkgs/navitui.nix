{ lib, pkgs, python3Packages, fetchFromGitHub }:

let
  ricekit = python3Packages.callPackage ./ricekit.nix {};
in
python3Packages.buildPythonApplication rec {
  pname = "navitui";
  version = "unstable-2026";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Gheat1";
    repo = "NaviTui";
    rev = "e0be713db1ea736ef7a7b411287eb27836234e56";
    hash = "sha256-IvGHT6HpqmHNlt7fkTzyeV6K/BfKbhuLuVLgdxg+NjU=";
  };

  build-system = with python3Packages; [
    setuptools
    wheel
  ];

  dependencies = with python3Packages; [
    textual
    httpx
    mpv
    textual-image
    ricekit
    dbus-fast
  ];

  pythonRemoveDeps = [ "python-mpv" ];

  makeWrapperArgs = [
    "--prefix" "LD_LIBRARY_PATH" ":" "${lib.getLib pkgs.mpv}/lib"
  ];

  doCheck = false;

  meta = {
    description = "Terminal UI Player for Navidrome";
    homepage = "https://github.com/Gheat1/NaviTui";
    license = lib.licenses.gpl3Plus;
    mainProgram = "navitui";
  };
}