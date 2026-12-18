{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "dux-icons";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "duxlabs-dev";
    repo = "dux-icons";
    tag = "v${version}";
    hash = "sha256-zWdjF1x7T/Oz4GzOBOyqBpu+q7NYyIWInw1fzPGAZac=";
  };

  vendorHash = null;

  subPackages = [ "cmd/dux-icons" ];

  meta = {
    description = "Freedesktop icon theme generated from Material colors";
    homepage = "https://duxlabs.dev/docs/dicons";
    license = lib.licenses.mit;
    mainProgram = "dux-icons";
    platforms = lib.platforms.linux;
  };
}
