# Wide cross-tracker matrix

Builds a wide numeric matrix with one row per date and one column per
"category - tracker" pair, used by analyses that need cross-tracker
comparisons (correlations, daily burden, anomaly detection).

## Usage

``` r
visible_matrix(visible, min_obs = 6L, exclude_funcap = TRUE)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- min_obs:

  Minimum non-missing observations a column must have to be retained.
  Defaults to 6.

- exclude_funcap:

  Whether to drop categories starting with `"Funcap"`.

## Value

A numeric matrix with date rownames (`as.character(<Date>)`).

## Details

Funcap categories are excluded by default since they are a separate
questionnaire whose scale is not comparable. Sparse or constant columns
(fewer than `min_obs` non-missing values, or zero variance) are dropped.

## Examples

``` r
v <- prepare_visible(visible_data)
dim(visible_matrix(v))
#> [1] 1096   33
```
