# Plot the tracker correlation matrix

Heatmap of [`tracker_correlations()`](tracker_correlations.md) output.

## Usage

``` r
plot_correlations(cm)
```

## Arguments

- cm:

  Correlation matrix from
  [`tracker_correlations()`](tracker_correlations.md) (with `NA` on the
  diagonal).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
m <- visible_matrix(v)
plot_correlations(tracker_correlations(m))
```
