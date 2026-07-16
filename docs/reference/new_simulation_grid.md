# Create a rectangular simulation grid

Coordinates use arbitrary simulation units. The vertical coordinate
starts at the hot lower boundary (`z = 0`) and increases toward the
surface.

## Usage

``` r
new_simulation_grid(nx, nz, dx = 1, dz = 1)
```

## Arguments

- nx:

  Number of horizontal grid cells. Must be at least 3.

- nz:

  Number of vertical grid cells. Must be at least 3.

- dx:

  Horizontal grid spacing.

- dz:

  Vertical grid spacing.

## Value

An object of class `grimbleth_grid`.

## Examples

``` r
grid <- new_simulation_grid(nx = 32, nz = 16)
grid
#> <grimbleth_grid> 32 x 16 cells; dx = 1, dz = 1
```
