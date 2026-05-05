# Correlation matrix of trackers

Computes the pairwise correlation matrix across columns of a tracker
matrix using pairwise complete observations. Optionally re-orders the
matrix so that similarly-behaving trackers sit near each other (using
`1 - |r|` as a distance and average-linkage hierarchical clustering).

## Usage

``` r
tracker_correlations(mat, reorder = TRUE, method = "pearson")
```

## Arguments

- mat:

  Numeric matrix from [`visible_matrix()`](visible_matrix.md).

- reorder:

  Whether to re-order rows and columns by clustering.

- method:

  Correlation method (`"pearson"`, `"spearman"`, or `"kendall"`).
  Defaults to `"pearson"`.

## Value

A numeric matrix of correlations with the same dimnames as `mat`,
possibly reordered. The diagonal is set to `NA` so the caller can locate
strongest off-diagonal pairs with
[`which.max()`](https://rdrr.io/r/base/which.min.html) /
[`which.min()`](https://rdrr.io/r/base/which.min.html).

## Examples

``` r
v <- prepare_visible(visible_data)
m <- visible_matrix(v)
if (ncol(m) >= 3L) tracker_correlations(m)[1:3, 1:3]
#>                                 Sleep - Sleep Gastrointestinal - Constipation
#> Sleep - Sleep                              NA                      -0.1357301
#> Gastrointestinal - Constipation    -0.1357301                              NA
#> Experience - Crash                 -0.1400558                       0.2100059
#>                                 Experience - Crash
#> Sleep - Sleep                           -0.1400558
#> Gastrointestinal - Constipation          0.2100059
#> Experience - Crash                              NA
```
