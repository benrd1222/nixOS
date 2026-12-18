# Project templates, all set up for devenv. Start a project with:
#   nix flake init -t ~/nixOS#template_name
#   devenv allow
#
# The template folders live in ../templates, outside modules/ to avoid import-tree loading them
{...}: {
  flake.templates = {
    r = {
      path = ../templates/r;
      description = "R project using the system's R setup through devenv";
    };
    r-package = {
      path = ../templates/r-package;
      description = "R package development: devtools, testthat, roxygen2 and check/test/doc commands, through devenv";
    };
    rust = {
      path = ../templates/rust;
      description = "Rust project through devenv (cargo, clippy, rustfmt, rust-analyzer)";
    };
  };
}
