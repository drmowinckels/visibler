# PEM lag correlations

For each demand tracker, correlates today's demand value with the
Stability Score `lag` days later. The lag with the strongest negative
correlation is the personal "PEM window" for that kind of strain.

## Usage

``` r
pem_lag_correlations(
  visible,
  trackers = exertion_trackers(),
  lags = 0:4,
  min_pairs = 15L,
  window = c("recent", "all")
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- trackers:

  Demand trackers to scan. Defaults to
  [`exertion_trackers()`](exertion_trackers.md).

- lags:

  Integer vector of lags (in days) to evaluate. Defaults to `0:4`.

- min_pairs:

  Minimum overlapping day-pairs required. Defaults to 15.

- window:

  One of `"recent"` (default; uses `visible$recent`) or `"all"` (all
  observations).

## Value

A data frame with columns `tracker`, `lag`, `r` (correlation), `n`
(overlapping pairs). Empty if no lag has enough data.

## Examples

``` r
v <- prepare_visible(visible_data)
pem_lag_correlations(v)
#>                  tracker lag          r   n
#> 1      Physically active   0  0.5375861 302
#> 2      Physically active   1  0.4223209 303
#> 3      Physically active   2  0.4180482 301
#> 4      Physically active   3  0.3361169 303
#> 5      Physically active   4  0.3382317 300
#> 6     Mentally demanding   0  0.4637926 309
#> 7     Mentally demanding   1  0.3723124 309
#> 8     Mentally demanding   2  0.3633048 312
#> 9     Mentally demanding   3  0.3478057 309
#> 10    Mentally demanding   4  0.3008851 307
#> 11    Socially demanding   0 -0.2381530 250
#> 12    Socially demanding   1 -0.2363823 254
#> 13    Socially demanding   2 -0.2691845 249
#> 14    Socially demanding   3 -0.2138536 249
#> 15    Socially demanding   4 -0.3050904 250
#> 16 Emotionally stressful   0 -0.2529852 248
#> 17 Emotionally stressful   1 -0.3019180 248
#> 18 Emotionally stressful   2 -0.2672906 249
#> 19 Emotionally stressful   3 -0.2283327 246
#> 20 Emotionally stressful   4 -0.2662022 248
```
