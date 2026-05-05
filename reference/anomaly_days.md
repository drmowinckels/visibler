# Anomaly days

Counts how many trackers were unusually far from their typical value on
each day, and flags days where the count exceeds a threshold.

## Usage

``` r
anomaly_days(mat, min_logged = 5L, sd_threshold = 2, min_spikes = NULL)
```

## Arguments

- mat:

  Numeric matrix from [`visible_matrix()`](visible_matrix.md).

- min_logged:

  Minimum trackers that must be logged on a day for it to be eligible.
  Defaults to 5.

- sd_threshold:

  Absolute z-score above which a tracker is considered "spiking".
  Defaults to 2.

- min_spikes:

  Minimum simultaneously-spiking trackers to flag a day. If `NULL`,
  defaults to `max(3, ceiling(0.10 * ncol(mat)))`.

## Value

A data frame with columns `odate`, `n_spikes`, `n_logged`, `flag`
(logical). Each tracker's z-score on each day is attached as the matrix
attribute `"z"`.

## Details

Trackers are z-scored across the full date range. A tracker "spikes" on
a day when its absolute z-score exceeds `sd_threshold`. A day is flagged
when at least `min_spikes` trackers spike at once.

## Examples

``` r
v <- prepare_visible(visible_data)
m <- visible_matrix(v)
if (ncol(m) >= 5L) head(anomaly_days(m))
#>        odate n_spikes n_logged  flag
#> 1 2023-05-01        0       30 FALSE
#> 2 2023-05-02        0       31 FALSE
#> 3 2023-05-03        0       31 FALSE
#> 4 2023-05-04        0       30 FALSE
#> 5 2023-05-05        1       27 FALSE
#> 6 2023-05-06        0       24 FALSE
```
