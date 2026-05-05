# Personal exertion envelope

Bins each day by total demand (sum of demand-tag values) into exertion
levels and computes the mean of the *next day's* Stability Score in each
bin.

## Usage

``` r
exertion_envelope(
  visible,
  trackers = exertion_trackers(),
  breaks = c(-0.5, 0.5, 3.5, 6.5, 9.5, 12.5),
  labels = c("Quiet (0)", "Light (1-3)", "Moderate (4-6)", "Busy (7-9)",
    "Very busy (10-12)"),
  min_n = 3L,
  window = c("recent", "all")
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- trackers:

  Demand trackers. Defaults to
  [`exertion_trackers()`](exertion_trackers.md).

- breaks:

  Numeric breaks for binning total demand. Default of
  `c(-0.5, 0.5, 3.5, 6.5, 9.5, 12.5)` mirrors the Visible Explorer site
  (Quiet / Light / Moderate / Busy / Very busy).

- labels:

  Bin labels. Must be one shorter than `breaks`.

- min_n:

  Minimum day-pairs per bin to retain. Defaults to 3.

- window:

  One of `"recent"` (default) or `"all"`.

## Value

A data frame with columns `ex_bin`, `n`, `mean_stab`, `se`. Empty if
fewer than two bins meet `min_n`.

## Examples

``` r
v <- prepare_visible(visible_data)
exertion_envelope(v)
#>              ex_bin  n mean_stab         se
#> 1       Light (1-3)  6  2.500000 0.34156503
#> 2    Moderate (4-6) 85  3.117647 0.08601310
#> 3        Busy (7-9) 60  3.166667 0.09848189
#> 4 Very busy (10-12)  6  2.833333 0.16666667
```
