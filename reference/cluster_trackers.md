# Hierarchical clustering of trackers

Wraps [`stats::hclust()`](https://rdrr.io/r/stats/hclust.html) over
`1 - |r|` to give a tree of trackers that move similarly. Returns the
bare hclust object so the caller can render it with their dendrogram
tool of choice.

## Usage

``` r
cluster_trackers(mat, method = "pearson", hclust_method = "ward.D2")
```

## Arguments

- mat:

  Numeric matrix from [`visible_matrix()`](visible_matrix.md).

- method:

  Correlation method (`"pearson"`, `"spearman"`, or `"kendall"`).
  Defaults to `"pearson"`.

- hclust_method:

  Linkage method passed to
  [`stats::hclust()`](https://rdrr.io/r/stats/hclust.html). Defaults to
  `"ward.D2"`.

## Value

An `hclust` object.

## Examples

``` r
v <- prepare_visible(visible_data)
m <- visible_matrix(v)
if (ncol(m) >= 3L) cluster_trackers(m)
#> 
#> Call:
#> stats::hclust(d = d, method = hclust_method)
#> 
#> Cluster method   : ward.D2 
#> Number of objects: 33 
#> 
```
