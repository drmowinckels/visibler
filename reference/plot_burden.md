# Plot daily symptom burden

Scatter of [`daily_burden()`](daily_burden.md) with a horizontal zero
line and a smoothed trend.

## Usage

``` r
plot_burden(burden)
```

## Arguments

- burden:

  Data frame from [`daily_burden()`](daily_burden.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_burden(daily_burden(visible_matrix(v)))
```
