# Blood is not in nixpkgs yet. This follows the prebuilt-release packaging from
# https://github.com/polyvariant/blood-nix and https://github.com/grisetio/blood-nix
# until it can be upstreamed.
{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  writeShellScriptBin,
  runCommand,
  clang,
  lld,
  llvmPackages,
  gitMinimal,
}:
let
  version = "0.0.28";
  inherit (stdenv.hostPlatform) system;

  source = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    rev = "c3b7430d145ebedb7248e0b92a86780d14c8c211";
    hash = "sha256-zrrGGLIhVESmj6Yd/4zyQJtJrrpoHn4gO2+DwNsaMEE=";
  };

  platforms = {
    x86_64-linux = {
      archive = "linux-x86_64";
      hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
    };
    aarch64-linux = {
      archive = "linux-arm64";
      hash = "sha256-ZXYQ82osCwQUimUfLxMI9Y7zBOEfKZGkt+CtIgfbG84=";
    };
  };

  platform = platforms.${system} or (throw "blood ${version} has no prebuilt release for ${system}");

  clangWrapper = writeShellScriptBin "clang" ''
    args=()
    for arg in "$@"; do
      case "$arg" in
        -fuse-ld=lld-[0-9]*) arg=-fuse-ld=lld ;;
        -print-prog-name=ld.lld-[0-9]*) arg=-print-prog-name=ld.lld ;;
      esac
      args+=("$arg")
    done
    set -- "''${args[@]}"

    prev=""
    for arg in "$@"; do
      if [ "$arg" = "--" ]; then
        break
      fi
      case "$arg" in
        --target=wasm*|-target=wasm*|--target=wasm64*|-target=wasm64*)
          exec ${lib.getExe' clang.cc "clang"} "$@"
          ;;
      esac
      if [ "$prev" = "-target" ] || [ "$prev" = "--target" ]; then
        case "$arg" in
          wasm32*|wasm64*)
            exec ${lib.getExe' clang.cc "clang"} "$@"
            ;;
        esac
      fi
      prev="$arg"
    done

    export NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING="''${NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING:-1}"
    exec ${lib.getExe' clang "clang"} "$@"
  '';

  cc = runCommand "blood-clang-${clang.version}" { } ''
    mkdir -p $out/bin
    ln -s ${clangWrapper}/bin/clang $out/bin/clang
    ln -s ${lib.getExe' lld "ld.lld"} $out/bin/ld.lld
  '';

  wrapperArgs = [
    "--set-default"
    "BLOOD_CC"
    "${cc}/bin/clang"
    "--set-default"
    "BLOOD_WASM_LD"
    "${lib.getExe' lld "wasm-ld"}"
    "--set-default"
    "BLOOD_TOOLCHAIN"
    "local"
    "--set-default"
    "BLOOD_GIT"
    "${lib.getExe' gitMinimal "git"}"
    "--suffix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      cc
      lld
      llvmPackages.llvm
      gitMinimal
    ]}"
  ];
in
stdenv.mkDerivation {
  pname = "blood";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${platform.archive}.tar.gz";
    hash = platform.hash;
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  # The standard library is sealed against the exact compiler binary, so it
  # must not be changed after it is rebuilt below.
  dontFixup = true;
  dontStrip = true;
  dontPatchELF = true;
  dontAutoPatchelf = true;

  nativeBuildInputs = [ makeWrapper ] ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optional stdenv.hostPlatform.isLinux stdenv.cc.cc.lib;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin $out/libexec/blood
    tar -xzf $src -C $out/libexec/blood
    chmod u+w $out/libexec/blood/blood $out/libexec/blood/blood-dev

    for program in blood blood-dev; do
      makeWrapper $out/libexec/blood/$program $out/bin/$program \
        ${lib.escapeShellArgs wrapperArgs}
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    autoPatchelf $out/libexec/blood/blood $out/libexec/blood/blood-dev
    chmod -R u+w $out/libexec/blood/std-store
    rm -rf $out/libexec/blood/std-store

    cp -R --no-preserve=mode ${source} $TMPDIR/blood-source
    chmod -R u+w $TMPDIR/blood-source
    (
      cd $TMPDIR/blood-source
      HOME=$TMPDIR $out/bin/blood build --std-store $out/libexec/blood/std-store
    )
  ''
  + ''
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    HOME=$TMPDIR $out/bin/blood --version | grep -F "blood ${version}"

    mkdir $TMPDIR/hello
    cd $TMPDIR/hello
    cat > package.blood <<'EOF'
    Package {
      name: "hello"
      entry: "hello.main"
    }
    EOF
    cat > main.blood <<'EOF'
    namespace hello

    pub fn main() -> u8 { 0 }
    EOF
    HOME=$TMPDIR $out/bin/blood build hello.main -o ./hello
    ./hello
  '';

  meta = {
    description = "Compiler and tooling for the Blood programming language";
    homepage = "https://github.com/anomalyco/blood";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "blood";
    platforms = lib.attrNames platforms;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
