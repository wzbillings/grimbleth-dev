# Changelog

## grimbleth 0.1.0

### New simulation package

- Converted the repository root into the `grimbleth` R package.
- Consolidated the earlier multi-repository project plan into this
  package, which now serves as the simulation engine, documentation
  site, vignette narrative, and eventual home for the course dataset
  pipeline.
- Added a compiled Rcpp finite-difference core for a stylized 2D
  Darcy-Boussinesq thermal convection cross-section.
- Added fixed hot-bottom, no-flux side, and linearized radiative surface
  cooling boundary behavior.
- Added automatic stability substeps, CFL diagnostics, streamfunction
  solver diagnostics, and non-finite-value checks.
- Added surface uplift, thermal subsidence/uplift, smoothing, and simple
  erosion for a one-dimensional elevation profile.
- Added directional orographic rainfall with moisture depletion, rain
  shadows, and optional seeded noise for elevation profiles and
  matrices.
- Added
  [`simulate_landscape()`](https://wzbillings.github.io/grimbleth/reference/simulate_landscape.md)
  for a one-call temperature, elevation, and rainfall workflow.
- Added S3 result classes, tidy coercion methods, plotting helpers,
  tests, and a worked vignette.

### Limitations

- All quantities use arbitrary simulation units unless calibrated by the
  user.
- The convection model is an educational Darcy-like surrogate, not a
  full Navier-Stokes, Stokes-flow, mantle-rheology, or plate-tectonics
  solver.
- The mantle cross-section produces a one-dimensional surface profile;
  matrix rainfall support is provided for externally supplied
  two-dimensional terrain.
- Groundwater, grimbleth transport, city placement, exposure, and
  Klaron’s gortensia incidence are intentionally outside this release.
