# Daily symptom burden

Reduces every day to a single number: the mean z-score across all
available trackers in `mat`. Positive values mean a worse-than-typical
day across many trackers; negative values mean an easier one.

## Usage

``` r
daily_burden(mat, min_logged = 5L)
```

## Arguments

- mat:

  Numeric matrix from [`visible_matrix()`](visible_matrix.md).

- min_logged:

  Minimum number of trackers that must be present on a day for it to be
  scored. Defaults to 5.

## Value

A data frame with columns `odate` (Date), `burden` (numeric mean
z-score) and `n_logged` (integer trackers contributing). Empty data
frame if no day meets `min_logged`.

## Details

Days with too few logged trackers are excluded.

## Examples

``` r
v <- prepare_visible(visible_data)
m <- visible_matrix(v)
if (ncol(m) >= 5L) head(daily_burden(m))
#>        odate      burden n_logged
#> 1 2023-05-01 -0.25685678       30
#> 2 2023-05-02  0.56849705       31
#> 3 2023-05-03  0.34930759       31
#> 4 2023-05-04 -0.22390321       30
#> 5 2023-05-05  0.07113066       27
#> 6 2023-05-06  0.06299450       24
```
