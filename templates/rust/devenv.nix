{pkgs, ...}: {
  env.DEVSHELL_NAME = "󱘗 rust/#D79784";

  languages.rust = {
    enable = true;
    # Default channel is "nixpkgs"
    # For rustup-style toolchains, uncomment one:
    # channel = "stable";   # or "beta" / "nightly"
    # targets = ["wasm32-unknown-unknown"];
  };

  packages = with pkgs; [cargo-watch cargo-edit];

  scripts = {
    rcheck.exec = "cargo fmt --check && cargo clippy -- -D warnings && cargo test";
  };

  enterShell = ''
    echo "Rust shell: $(rustc --version) | rcheck"
  '';
}
