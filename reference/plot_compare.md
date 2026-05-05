# Plot a two-tracker comparison

Returns the overlay (z-scored time series for both trackers) and the
cross-correlation function as a stacked **patchwork** composition.

## Usage

``` r
plot_compare(compare, a = NULL, b = NULL)
```

## Arguments

- compare:

  Result of [`compare_trackers()`](compare_trackers.md).

- a, b:

  Tracker names corresponding to the comparison. Used purely for axis
  labelling. If `NULL` (default), inferred from `compare$paired`.

## Value

A `patchwork` object (a `ggplot` subclass).

## Examples

``` r
v <- prepare_visible(visible_data)
plot_compare(compare_trackers(v, "HR Variability", "Stability Score"))
```
