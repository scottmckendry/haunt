# Build libghostty-vt from Ghostty's source without taking Ghostty's flake as
# an input. Adapted from nix/libghostty-vt.nix at the pinned revision.
{
  callPackage,
  lib,
  stdenv,
  fetchFromGitHub,
  git,
  pkg-config,
  zig_0_17,
  darwin,
  fixDarwinDylibNames,
  xcbuild,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libghostty-vt";
  version = "1.0.2+573c4a2-nix";

  # Must match GHOSTTY_COMMIT in libghostty-vt-sys's build.rs.
  src = fetchFromGitHub {
    owner = "ghostty-org";
    repo = "ghostty";
    rev = "573c4a21e02311ae87844af26b6a7a179f82858e";
    hash = "sha256-/l6pAeGSLe2+ttGl/GvJJzXdHP8rg6wPhuKeyQ42QAo=";
  };

  deps = callPackage ./zig-packages.nix { inherit zig_0_17; };

  nativeBuildInputs = [
    git
    pkg-config
    zig_0_17
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.cctools
    fixDarwinDylibNames
    xcbuild
  ];

  buildInputs = [ ];

  doCheck = false;
  dontSetZigDefaultFlags = true;

  zigBuildFlags = [
    "--system"
    "${finalAttrs.deps}"
    "-Dlib-version-string=${finalAttrs.version}"
    "-Dcpu=baseline"
    "-Doptimize=ReleaseFast"
    "-Dapp-runtime=none"
    "-Demit-lib-vt=true"
    "-Dsimd=true"
  ];

  outputs = [
    "out"
    "dev"
  ];

  postInstall = ''
    mkdir -p "$dev/lib"
    mv "$out/lib/libghostty-vt.a" "$dev/lib/"
  '';

  postFixup = ''
    substituteInPlace "$dev/lib/pkgconfig/libghostty-vt-static.pc" \
      --replace-fail "$out" "$dev"
  '';

  meta = {
    homepage = "https://ghostty.org";
    license = lib.licenses.mit;
    platforms = zig_0_17.meta.platforms;
    pkgConfigModules = [
      "libghostty-vt"
      "libghostty-vt-static"
    ];
  };
})
