
<!-- README.md is generated from README.Rmd. Please edit that file -->

# visibler

<!-- badges: start -->

[![R-CMD-check](https://github.com/drmowinckels/visibler/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/drmowinckels/visibler/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/drmowinckels/visibler/graph/badge.svg)](https://app.codecov.io/gh/drmowinckels/visibler)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

`visibler` parses CSV exports from the
[Visible](https://www.makevisible.com/) app and provides analytical
helpers used by people with long COVID and ME/CFS to make sense of their
tracking data — stretch detection, change-point detection,
menstrual-cycle alignment, pacing scores, crash episodes, recovery
trajectories and anomaly detection.

The package separates **data preparation and computation** from
**visualisation**. Each analysis returns a tidy data frame; each
`plot_*()` returns a deliberately under-styled `ggplot` you can re-theme
to match your site, report, or [WebR](https://docs.r-wasm.org/webr/)
page like the [Visible
Explorer](https://github.com/drmowinckels/visible).

## Installation

``` r
# install.packages("pak")
pak::pak("drmowinckels/visibler")
```

## Quick start

The package ships with `visible_data`, a synthetic three-year export you
can use to explore the API without your own file:

``` r
library(visibler)

v <- prepare_visible(visible_data)
v
#> <visible export>
#>   observations : 30,772 rows over 1096 days
#>   trackers     : 61  |  categories : 22  |  notes : 22
#>   span         : 2023-05-01 -> 2026-04-30 (1095 days, multi-year)
#>   recent       : from 2025-04-30 (your last 12 months)
```

When you have your own CSV from the Visible app, swap `visible_data` for
`read_visible("visible.csv")`.

``` r
head(category_counts(v))
#>           category    n
#> 1            Brain 6240
#> 2 Gastrointestinal 4179
#> 3      Measurement 3042
#> 4          Sensory 2689
#> 5             Pain 2595
#> 6          Muscles 1854

stability_stretches(v)
#> $best
#> $best$start
#> [1] "2024-08-01"
#> 
#> $best$end
#> [1] "2024-12-17"
#> 
#> $best$length
#> [1] 139
#> 
#> $best$mean
#> [1] 3.209438
#> 
#> 
#> $worst
#> $worst$start
#> [1] "2023-07-24"
#> 
#> $worst$end
#> [1] "2023-08-31"
#> 
#> $worst$length
#> [1] 39
#> 
#> $worst$mean
#> [1] 1.640232
#> 
#> 
#> $median
#> [1] 2.25
#> 
#> $margin
#> [1] 0.25
```

Cross-tracker analyses share a wide matrix:

``` r
m <- visible_matrix(v)
dim(m)
#> [1] 1096   33

head(daily_burden(m))
#>        odate      burden n_logged
#> 1 2023-05-01 -0.25685678       30
#> 2 2023-05-02  0.56849705       31
#> 3 2023-05-03  0.34930759       31
#> 4 2023-05-04 -0.22390321       30
#> 5 2023-05-05  0.07113066       27
#> 6 2023-05-06  0.06299450       24
```

Change-point, cycle and pacing helpers take the prepared `visible`
object:

``` r
detect_change_points(v)
detect_cycles(v)
cycle_summary(v)
funcap_daily(v)

pem_lag_correlations(v)
exertion_envelope(v)
pacing_score(v)
crash_episodes(v)
recovery_trajectory(v)

tracker_summary(v, "Stability Score")
compare_trackers(v, "HR Variability", "Stability Score")
```

Each function returns a tidy data frame (or short list).

## Plotting

Every analysis has a paired `plot_*()` helper that returns a plain
`ggplot`:

``` r
plot_trends(v, stretches = stability_stretches(v))
```

<img src="man/figures/README-plot-trends-1.png" alt="Faceted line chart of HRV, Resting HR and Stability Score over three years" width="100%" />

``` r
plot_pacing(pacing_score(v))
```

<img src="man/figures/README-plot-pacing-1.png" alt="Filled-area chart of pacing score with positive (resting) and negative (pushing) regions" width="100%" />

The full set:

``` r
plot_category_counts(v)
plot_stability_calendar(v)
plot_trends(v, stretches = stability_stretches(v))
plot_burden(daily_burden(m))
plot_change_points(v)

plot_correlations(tracker_correlations(m))
plot_clusters(cluster_trackers(m))
plot_compare(compare_trackers(v, "HR Variability", "Stability Score"))
plot_anomalies(anomaly_days(m))

plot_cycle_summary(cycle_summary(v))
plot_funcap(funcap_daily(v))

plot_pem(pem_lag_correlations(v))
plot_envelope(exertion_envelope(v))
plot_pacing(pacing_score(v))
plot_crashes(crash_episodes(v))
plot_recovery(recovery_trajectory(v))

plot_tracker(v, "Stability Score")
```

## Privacy

`visibler` performs all analyses locally on the data frame you hand it.
The package never makes a network call.
