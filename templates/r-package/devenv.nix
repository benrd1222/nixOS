# R package development.
{inputs, ...}: {
  imports = [inputs.nix.devenvModules.r];

  rProject = {
    label = "󰏗 pkg/magenta";

    packages = rp:
      with rp; [
        testthat
        roxygen2
        usethis
        lintr
        styler
        covr

        # This package's own dependencies: everything under Imports and
        # Suggests in DESCRIPTION. Keep this list in step with that file.
      ];

    rstudio.enable = true;
  };

  scripts = {
    rdoc.exec = "Rscript -e 'devtools::document()'";
    rtest.exec = "Rscript -e 'devtools::test()'";
    rcheck.exec = "Rscript -e 'devtools::check(manual = FALSE)'";
    rlint.exec = "Rscript -e 'lintr::lint_package()'";
    rstyle.exec = "Rscript -e 'styler::style_pkg()'";
  };

  enterShell = ''
    echo "R package shell: rdoc | rtest | rcheck | rlint | rstyle"
  '';
}
