# Recovery trajectories around anomaly days

For every "anomaly day" (a day where many trackers were unusually high
or low at once), aligns the next `horizon` days side by side and
averages each tracker's distance from its typical value. Resting HR is
inverted so that "down" always means worse than usual across trackers.

## Usage

``` r
recovery_trajectory(
  visible,
  mat = NULL,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  horizon = 14L,
  sd_threshold = 2,
  min_spikes = NULL,
  min_n = 2L,
  invert_trackers = "Resting HR",
  window_recent = TRUE
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- mat:

  Matrix from [`visible_matrix()`](visible_matrix.md) used to detect
  anomalies. If `NULL`, computed automatically.

- trackers:

  Outcome trackers to follow after each anomaly. Defaults to
  `c("HR Variability", "Resting HR", "Stability Score")`.

- horizon:

  Days after each anomaly to track. Defaults to 14.

- sd_threshold:

  Per-tracker absolute z-score above which a tracker counts as "spiking"
  on a given day. Defaults to 2.

- min_spikes:

  Minimum trackers that must spike together for a day to be flagged as
  anomalous. If `NULL`, defaults to `max(3, ceiling(0.10 * ncol(mat)))`.

- min_n:

  Minimum overlapping observations required at each lag. Defaults to 2.

- invert_trackers:

  Trackers whose z-scores should be sign-flipped so that
  lower-than-usual is "worse". Defaults to `"Resting HR"`.

- window_recent:

  Whether to restrict anomaly dates to `visible$recent_cutoff` onwards.
  Defaults to `TRUE`.

## Value

A data frame with columns `tracker`, `days_after`, `mean_z` (mean
z-score, "down = worse"), `se`, `n`. Empty if fewer than three anomaly
days are detected.

## Examples

``` r
v <- prepare_visible(visible_data)
recovery_trajectory(v)
#>            tracker days_after    mean_z         se   n
#> 1   HR Variability          0 0.6064959 0.04991392 336
#> 2   HR Variability          1 0.6042386 0.05001192 335
#> 3   HR Variability          2 0.6042927 0.05016185 334
#> 4   HR Variability          3 0.6034144 0.05030500 333
#> 5   HR Variability          4 0.6062731 0.05037521 332
#> 6   HR Variability          5 0.6053955 0.05051996 331
#> 7   HR Variability          6 0.6053955 0.05051996 331
#> 8   HR Variability          7 0.6073363 0.05063588 330
#> 9   HR Variability          8 0.6074007 0.05078998 329
#> 10  HR Variability          9 0.6069919 0.05094342 328
#> 11  HR Variability         10 0.6037310 0.05099465 327
#> 12  HR Variability         11 0.6009265 0.05107390 326
#> 13  HR Variability         12 0.5981047 0.05115304 325
#> 14  HR Variability         13 0.5981047 0.05115304 325
#> 15  HR Variability         14 0.5991003 0.05130145 324
#> 16      Resting HR          0 0.6029586 0.04934218 336
#> 17      Resting HR          1 0.5996250 0.04937662 335
#> 18      Resting HR          2 0.5975275 0.04947996 334
#> 19      Resting HR          3 0.5985665 0.04961783 333
#> 20      Resting HR          4 0.6008753 0.04971360 332
#> 21      Resting HR          5 0.6050990 0.04968373 331
#> 22      Resting HR          6 0.6050990 0.04968373 331
#> 23      Resting HR          7 0.6068060 0.04980509 330
#> 24      Resting HR          8 0.6078859 0.04994496 329
#> 25      Resting HR          9 0.6076935 0.05009709 328
#> 26      Resting HR         10 0.6074999 0.05025016 327
#> 27      Resting HR         11 0.6073051 0.05040416 326
#> 28      Resting HR         12 0.6077545 0.05055748 325
#> 29      Resting HR         13 0.6077545 0.05055748 325
#> 30      Resting HR         14 0.6101487 0.05065686 324
#> 31 Stability Score          0 0.7847721 0.04708591 336
#> 32 Stability Score          1 0.7853837 0.04722269 335
#> 33 Stability Score          2 0.7859990 0.04736027 334
#> 34 Stability Score          3 0.7866180 0.04749865 333
#> 35 Stability Score          4 0.7872407 0.04763784 332
#> 36 Stability Score          5 0.7878672 0.04777784 331
#> 37 Stability Score          6 0.7878672 0.04777784 331
#> 38 Stability Score          7 0.7884974 0.04791867 330
#> 39 Stability Score          8 0.7891315 0.04806034 329
#> 40 Stability Score          9 0.7897695 0.04820284 328
#> 41 Stability Score         10 0.7904114 0.04834619 327
#> 42 Stability Score         11 0.7910572 0.04849039 326
#> 43 Stability Score         12 0.7917070 0.04863545 325
#> 44 Stability Score         13 0.7917070 0.04863545 325
#> 45 Stability Score         14 0.7923608 0.04878139 324
```
