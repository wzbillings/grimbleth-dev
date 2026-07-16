# Grimbleth Pkgdown Rebuild Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rename the package to `grimbleth`, retire the development-diary book, and rebuild the repository as a single package-centered project with pkgdown vignettes and a future dataset-generation pipeline.

**Architecture:** The R package is the organizing unit. `README.md` is the pkgdown home page, `vignettes/` contains the narrative workflow, `R/` and `src/` contain the reusable simulation engine, `data-raw/` or `pipeline/` will later contain the reproducible course dataset pipeline, and `docs/` is generated pkgdown output. The former three-repo plan is replaced by a one-repo plan: this repository becomes the eventual `grimbleth` package and website.

**Tech Stack:** R package, Rcpp, roxygen2, knitr/rmarkdown vignettes, pkgdown, testthat, GitHub repository settings.

---

### Task 1: Capture One-Repo Direction In The Development Plan

**Files:**
- Modify: `dev/superpowers/specs/2026-06-14-pkgdown-vignette-rebuild-design.md`
- Create: `dev/superpowers/plans/2026-07-16-pkgdown-vignette-rebuild.md`

- [ ] **Step 1: Update the design spec**

Add a section stating that the original `grimbleth-dev`, `grimbleth-tools`, and `grimbleth` split is retired. The single repository will contain the package, pkgdown site, vignettes, and a future pipeline for the final teaching dataset.

- [ ] **Step 2: Verify the design text**

Run: `rg -n "three-repo|single repository|final teaching dataset" dev/superpowers/specs/2026-06-14-pkgdown-vignette-rebuild-design.md dev/superpowers/plans/2026-07-16-pkgdown-vignette-rebuild.md`

Expected: Matches in both the spec and this plan.

### Task 2: Rename The Package Locally

**Files:**
- Modify: `DESCRIPTION`
- Modify: `NAMESPACE`
- Modify: `R/grimbleth-package.R`
- Modify: `src/RcppExports.cpp`
- Modify: `src/mantle_core.cpp`
- Modify: `R/RcppExports.R`
- Modify: `man/*.Rd`
- Modify: `README.md`
- Modify: `NEWS.md`
- Modify: `tests/testthat.R`
- Move: `grimbleth-dev.Rproj` to `grimbleth.Rproj`

- [ ] **Step 1: Rename user-facing package metadata**

Set `Package: grimbleth` in `DESCRIPTION`, update package-title text to `grimbleth`, add `pkgdown` to `Suggests`, and update examples to call `library(grimbleth)`.

- [ ] **Step 2: Rename native registration**

Regenerate or update Rcpp registration so `.Call()` uses `_grimbleth_cpp_mantle_simulation`, `R_init_grimbleth`, and `useDynLib(grimbleth, .registration = TRUE)`.

- [ ] **Step 3: Rename generated help aliases**

Regenerate or update roxygen help so package-level aliases and generated examples no longer refer to `grimblethsim`.

- [ ] **Step 4: Verify no stale local package-name references remain**

Run: `rg -n "grimblethsim|grimbleth-dev\\.Rproj" -g "!docs/**" -g "!renv/library/**" -g "!dev/**"`

Expected: No matches except intentional historical notes if explicitly kept.

### Task 3: Replace The Diary With Pkgdown Vignettes

**Files:**
- Create: `_pkgdown.yml`
- Create: `vignettes/overview.Rmd`
- Create: `vignettes/mantle-convection.Rmd`
- Create: `vignettes/orographic-rainfall.Rmd`
- Delete: `_quarto.yml`
- Delete: `index.qmd`
- Delete: `mantle-convection-cooling.qmd`
- Delete: `references.qmd`
- Delete: `references.bib`
- Delete: `_freeze/`
- Delete: `docs/`
- Delete: `vignettes/mantle-convection-rainfall.Rmd`

- [ ] **Step 1: Add pkgdown configuration**

Create `_pkgdown.yml` with the site URL, navbar, ordered article list, reference groups, and `docs/` destination.

- [ ] **Step 2: Add overview vignette**

Write `vignettes/overview.Rmd` with the teaching scenario, one-repo organization, implemented stages, draft future steps, and final dataset pipeline direction.

- [ ] **Step 3: Add mantle convection vignette**

Write `vignettes/mantle-convection.Rmd` showing `new_simulation_grid()`, `mantle_params()`, `simulate_mantle_convection()`, saved snapshots, diagnostics, tidy extraction, plots, custom initial state, and optional larger run.

- [ ] **Step 4: Add rainfall vignette**

Write `vignettes/orographic-rainfall.Rmd` showing `rainfall_params()`, `simulate_rainfall()`, one-dimensional terrain, matrix terrain, seeded noise, tidy extraction, plots, and `simulate_landscape()`.

- [ ] **Step 5: Remove diary-only sources and generated output**

Remove Quarto book sources and generated Quarto output so pkgdown owns `docs/`.

### Task 4: Regenerate Package Documentation And Site

**Files:**
- Modify: `NAMESPACE`
- Modify: `man/*.Rd`
- Modify: `docs/**`

- [ ] **Step 1: Regenerate Rcpp attributes**

Run: `Rscript -e "Rcpp::compileAttributes()"`

Expected: `R/RcppExports.R` and `src/RcppExports.cpp` use the `grimbleth` package name.

- [ ] **Step 2: Regenerate roxygen documentation**

Run: `Rscript -e "roxygen2::roxygenise()"`

Expected: `NAMESPACE` and `man/` are regenerated for package `grimbleth`.

- [ ] **Step 3: Build vignettes**

Run: `Rscript -e "tools::buildVignettes(dir = '.')"`

Expected: All vignettes build.

- [ ] **Step 4: Build pkgdown site**

Run: `Rscript -e "pkgdown::build_site()"`

Expected: `docs/index.html`, article pages, reference pages, and search metadata are generated.

### Task 5: Verify The Package

**Files:**
- No source edits expected unless verification reveals an issue.

- [ ] **Step 1: Run tests**

Run: `Rscript -e "testthat::test_local()"`

Expected: All testthat tests pass.

- [ ] **Step 2: Build source package**

Run: `R CMD build .`

Expected: A `grimbleth_*.tar.gz` source package is created.

- [ ] **Step 3: Check source package**

Run: `R CMD check --no-manual grimbleth_*.tar.gz`

Expected: Check exits successfully. Any notes or warnings are reviewed and either fixed or reported.

- [ ] **Step 4: Search for stale names and diary scaffolding**

Run: `rg -n "grimblethsim|Grimbleth Development Diary|_quarto|mantle-convection-cooling" -g "!renv/library/**" -g "!dev/**"`

Expected: No unintended stale references remain.

### Task 6: Rename GitHub Repository

**Files:**
- Modify: local git remote configuration if the GitHub repository rename succeeds.

- [ ] **Step 1: Confirm current remote**

Run: `git remote -v`

Expected: Remote points at `wzbillings/grimbleth-dev`.

- [ ] **Step 2: Rename GitHub repository**

Use the GitHub connector or `gh repo rename grimbleth --repo wzbillings/grimbleth-dev --yes`.

Expected: GitHub repository is renamed from `wzbillings/grimbleth-dev` to `wzbillings/grimbleth`.

- [ ] **Step 3: Update local remote**

Run: `git remote set-url origin https://github.com/wzbillings/grimbleth.git`

Expected: `git remote -v` shows `wzbillings/grimbleth`.

### Task 7: Review And Commit

**Files:**
- All files changed by the rebuild.

- [ ] **Step 1: Review the diff**

Run: `git diff --stat` and `git diff --check`

Expected: The diff contains the package rename, pkgdown rebuild, vignettes, and generated site without whitespace errors.

- [ ] **Step 2: Stage changes**

Run: `git add -A`

Expected: All intentional changes are staged.

- [ ] **Step 3: Commit changes**

Run: `git -c commit.gpgsign=false commit -m "docs: rebuild as grimbleth pkgdown site"`

Expected: A local commit records the rebuild.
