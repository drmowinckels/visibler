# Plot Funcap functional capacity

Faceted line + smoothing chart for each Funcap domain, ordered by recent
mean (most-limited first).

## Usage

``` r
plot_funcap(funcap)
```

## Arguments

- funcap:

  Data frame from [`funcap_daily()`](funcap_daily.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_funcap(funcap_daily(v))
```
