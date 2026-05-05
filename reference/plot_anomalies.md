# Plot anomaly days

Bar chart of [`anomaly_days()`](anomaly_days.md) output, with flagged
days highlighted and a horizontal threshold line.

## Usage

``` r
plot_anomalies(anomalies)
```

## Arguments

- anomalies:

  Data frame from [`anomaly_days()`](anomaly_days.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_anomalies(anomaly_days(visible_matrix(v)))
```
