# Plot PEM lag correlations

Faceted bar chart of [`pem_lag_correlations()`](pem_lag_correlations.md)
output. The bar with the largest absolute correlation per tracker is
highlighted.

## Usage

``` r
plot_pem(pem)
```

## Arguments

- pem:

  Data frame from [`pem_lag_correlations()`](pem_lag_correlations.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_pem(pem_lag_correlations(v))
```
