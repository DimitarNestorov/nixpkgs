{
  rustPlatform,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hickory-repro";
  version = "0.1.0";

  src = ./.;
  cargoLock.lockFile = ./Cargo.lock;

  passthru.test = testers.runCommand {
    name = "hickory-repro-test";

    script = ''
      ${finalAttrs.finalPackage}/bin/hickory-repro
      touch $out
    '';
  };
})
