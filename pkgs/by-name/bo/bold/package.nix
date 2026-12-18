{
  lib,
  stdenv,
  fetchFromCodeberg,
  callPackage,
  zig_0_15,
  versionCheckHook,
  gitUpdater,
}:

let
  zig = zig_0_15;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bold";
  version = "0.2.0-unstable-2025-07-22";

  src = fetchFromCodeberg {
    owner = "kubkon";
    repo = "bold";
    rev = "ec7fd579c1c92a49cd1bd94da9081e9b8b24e2f4";
    hash = "sha256-PJtWK2xHdrVHcW/KFlDIu+7SMNLee1cx8XoVg9TmQzo=";
    postFetch = ''
      patch -d $out -p1 < ${./zig-0.15.patch}
      patch -d $out -p1 < ${./nix-tests.patch}
      for f in "$out"/src/*.zig "$out"/src/dyld_info/*.zig "$out"/test/*.zig; do
        sed -i 's/std\.ArrayList(/std.array_list.Managed(/g' "$f"
      done
      sed -i 's/bold 0\.2\.0 /bold ${finalAttrs.version} /' "$out/src/Options.zig"
    '';
  };

  preBuild = ''
    export CLANG_MODULE_CACHE_PATH="$TMPDIR/clang-module-cache"
    mkdir -p "$CLANG_MODULE_CACHE_PATH"
  '';

  postConfigure = ''
    mkdir -p "$TMPDIR/zig-packages"
    cp -rL ${callPackage ./deps.nix { }}/* "$TMPDIR/zig-packages/"
    chmod -R u+w "$TMPDIR/zig-packages"
    for pkg in "$TMPDIR"/zig-packages/zig_dis_x86_64-*; do
      patch -d "$pkg" -p1 < ${./zig-dis-x86_64-0.15.patch}
    done
    ln -s "$TMPDIR/zig-packages" "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [
    zig
  ];

  doCheck = true;
  zigCheckFlagsArray = [ "-Dnix" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-v";

  passthru = {
    updateScript = gitUpdater { rev-prefix = "v"; };
  };

  meta = {
    description = "Drop-in replacement for Apple system linker ld";
    homepage = "https://codeberg.org/kubkon/bold";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ DimitarNestorov ];
    platforms = lib.platforms.darwin;
    mainProgram = "bold";
  };
})
