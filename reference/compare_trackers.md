# Compare two trackers

Returns the data needed to overlay two trackers on a shared timeline
(each rescaled to its own typical value via z-scoring) and a
cross-correlation function showing whether one tracker tends to lead the
other.

## Usage

``` r
compare_trackers(visible, a, b, max_lag = 14L, min_pairs = 10L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- a, b:

  Tracker names. Must differ.

- max_lag:

  Maximum lag (in days) for the CCF. Defaults to 14.

- min_pairs:

  Minimum days with both trackers logged required. Defaults to 10.

## Value

A list with elements:

- `scaled` - data frame `tracker`, `odate`, `value`, `z`

- `paired` - data frame of days where both trackers are non-missing,
  with one column per tracker

- `r` - Pearson correlation across `paired`

- `n_paired` - integer

- `ccf` - data frame `lag`, `r` (cross-correlation values)

- `best_lag` - row of `ccf` with the largest absolute `r`

## Examples

``` r
v <- prepare_visible(visible_data)
cmp <- compare_trackers(v, "HR Variability", "Stability Score")
cmp$best_lag
#>   lag        r
#> 1   0 0.740165
```
