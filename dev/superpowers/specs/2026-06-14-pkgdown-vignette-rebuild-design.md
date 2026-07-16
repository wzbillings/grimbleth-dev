# Pkgdown and Vignette Rebuild Design

## Objective

Turn the repository into a clean R package named `grimbleth` whose public
documentation is a pkgdown site. Replace the standalone development diary with
a set of package vignettes that explain the simulation in workflow order and
show the functionality that is currently implemented.

## Package Identity

- Rename the package from `grimblethsim` to `grimbleth` everywhere that affects
  installation, loading, native routine registration, generated help, tests,
  and examples.
- Keep the existing GitHub repository and issue URLs because the repository is
  still named `grimbleth-dev` until the GitHub repository is renamed as part of
  this rebuild.
- Rename the RStudio project file to `grimbleth.Rproj` so the local project
  identity matches the package.
- Preserve the current simulation API and result classes. Class names such as
  `grimbleth_sim` already match the new package name and do not need migration.

## Repository Organization

The earlier three-repo vision is retired. Instead of splitting development
notes, package tools, and the final teaching simulation across `grimbleth-dev`,
`grimbleth-tools`, and `grimbleth`, this repository becomes the single
package-centered home for the project. The `grimbleth` package will contain the
simulation engine, pkgdown site, narrative vignettes, and a future reproducible
pipeline that produces the final simulated dataset for course use. A separate
learning or exploration website can be created later only if the course-facing
material grows into a product with needs beyond package documentation.

## Documentation Architecture

The package sources are the only maintained documentation sources:

1. `README.md` is the pkgdown home page. It introduces the teaching scenario,
   states the package's scientific limitations, gives a minimal runnable
   example, and directs readers to the workflow articles.
2. `vignettes/overview.Rmd` is the project roadmap. It explains the intended
   end-to-end data-generating process, identifies implemented stages, and marks
   unresolved scientific or design choices as drafts rather than presenting
   them as settled requirements.
3. `vignettes/mantle-convection.Rmd` documents the first workflow stage. It
   demonstrates grid and parameter construction, direct mantle simulation,
   deterministic seeds, saved snapshots, temperature and elevation plots,
   diagnostics, tidy extraction, custom initial conditions, and a larger
   optional run. It explicitly distinguishes the educational surrogate from a
   validated geophysical solver.
4. `vignettes/orographic-rainfall.Rmd` documents the implemented rainfall stage
   separately. It demonstrates one-dimensional and matrix terrain, directional
   wind, moisture depletion, seeded noise, plotting, tidy extraction, and the
   `simulate_landscape()` convenience workflow that connects mantle-derived
   elevation to rainfall.
5. Generated roxygen reference pages remain the authoritative function-level
   API documentation.

The former Quarto book sources, frozen execution data, bibliography files that
are no longer cited, and generated Quarto site are removed. This avoids two
navigation systems and two competing narratives.

## Pkgdown Site

Add `_pkgdown.yml` with:

- the GitHub Pages URL for the existing repository;
- a navbar linking to the overview, articles, reference, and changelog;
- an articles menu ordered according to the simulation workflow;
- reference groups for setup, simulation, and result inspection;
- a conventional Bootstrap theme with accessible light and dark syntax
  highlighting;
- `docs/` as the generated site destination.

The built site is committed under `docs/`, replacing the current Quarto output,
so the repository can continue to serve GitHub Pages without an additional
deployment prerequisite.

## Build Metadata

- Add `pkgdown` to `Suggests` and update `VignetteBuilder` only if the selected
  vignette engine requires it. The vignettes will remain standard knitr and
  rmarkdown package vignettes.
- Replace Quarto-specific entries in `.Rbuildignore` and `.gitignore` with
  pkgdown and renamed-project entries.
- Regenerate `NAMESPACE`, `man/`, and Rcpp registration after the package rename
  rather than hand-maintaining generated files.
- Update `README.md`, `NEWS.md`, package-level roxygen text, examples, and test
  bootstrap code to use `grimbleth`.

## Verification

The rebuild is complete when all of the following succeed from a clean session:

1. Rcpp attributes and roxygen documentation generate without stale
   `grimblethsim` registration or package aliases.
2. `devtools::test()` passes.
3. `devtools::build_vignettes()` builds all workflow articles.
4. `pkgdown::build_site()` builds the complete site into `docs/`.
5. `R CMD build` and `R CMD check --no-manual` succeed for package `grimbleth`.
6. A repository search finds no unintended references to `grimblethsim` or the
   retired development diary.

## Scope Boundaries

This work reorganizes and documents the package. It does not change the
scientific algorithms, calibrate arbitrary simulation units, implement future
roadmap stages, rename public functions, or rename existing S3 result classes.
