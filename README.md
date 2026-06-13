
# grimbleth-dev

<!-- badges: start -->
<!-- badges: end -->

`grimbleth-dev` is a repo dedicated to exploring a data simulation for the following prompt.

> Suppose the Queen of Caldwych is holding court in her capital city of Harcrest when her Royal Chief Epidemiologist (you can pretend that's you, if you want) tells her, "Your Grace! I fear the grimbleth in our nation's water supply is a cause of excess cases of Klaron's gortensia beyond what can be explained by other factors!"
> Being a kind and benevolent monarch, the Queen immediately commissions a 3 year prospective study to identify all incident cases of Klaron's gortensia in a spatially representative sample of 23 cities in Caldwych, including Harcrest. She also provides funding for a representative sampling of the concentration of grimbleth in the municipal drinking water supply using the latest and greatest assay that can detect parts per million to the nearest hundreth accurately.
> You can also assume the temperature and population measurements are completely accurate.
> You know that Klaron's gortensia is a chronic multifactorial condition with no single deterministic cause. Several environmental, (epi)genetic, and time-varying exposures can contribute to the development of Klaron's gortensia. You can assume that we have a 100\% accurate diagnostic method for Klaron's gortensia.

The repository root now contains `grimblethsim`, while the existing Quarto
development diary remains alongside it as development material.

## Terrain and climate package

`grimblethsim` 0.1.0 is the first working terrain and climate module. It
simulates a stylized two-dimensional mantle cross-section, derives a
one-dimensional surface elevation profile, and applies directional orographic
rainfall. All quantities use arbitrary simulation units, and the model is
intended for teaching and synthetic-data generation rather than validated
geophysics.

Install the local package and run a small reproducible landscape:

```r
install.packages(".", repos = NULL, type = "source")
library(grimblethsim)

landscape <- simulate_landscape(
  grid = new_simulation_grid(nx = 32, nz = 16),
  mantle = mantle_params(rayleigh = 8, time_step = 0.005),
  rainfall = rainfall_params(wind = "east", noise_sd = 0.05),
  n_steps = 40,
  save_every = 10,
  seed = 2026
)

plot_temperature(landscape, snapshot = "final")
plot_elevation(landscape)
plot_rainfall(landscape)
```

The returned object exposes temperature and elevation histories, final
velocity and streamfunction fields, rainfall, moisture, settings, seeds, and
numerical diagnostics. Use `tibble::as_tibble()` with `component =
"temperature"`, `"elevation"`, `"velocity"`, or `"rainfall"` for long-form
inspection.

Run the tests and vignette with:

```r
devtools::test()
devtools::build_vignettes()
vignette("mantle-convection-rainfall", package = "grimblethsim")
```

The original Quarto development diary can still be rendered separately with
`quarto render`.

## Bug and typo reports

- [GH Issues](https://github.com/wzbillings/grimbleth-dev/issues) for
  questions or typos or comments or things that I said that are
  incorrect are welcome!
- Since this repo is for my personal exploration, I don’t
  plan to accept contributions at this time. However, PRs for typos,
  etc. are appreciated. (PRs authored by any slop bot will be auto-rejected.)

## Reuse

- All materials that I did not create do not belong to me and are included
  under fair use for educational purposes.
- Any original text or images I create are licensed under the [Creative
  Commons BY-NC-sa 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)
  license.
- Any original code that I write is licensed under the [GNU AGPL 3.0
  license](https://www.gnu.org/licenses/agpl-3.0.en.html).
- All `R` code and any packages that were not created by me are subject
  to their original licensing.
- Any external tool I use that was not created by me is subject to its original
  licensing and used here under the stipulations of its license.
