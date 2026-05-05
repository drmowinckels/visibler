# Plot the tracker dendrogram

Dendrogram of [`cluster_trackers()`](cluster_trackers.md) output.

## Usage

``` r
plot_clusters(hc, strip_prefix = TRUE)
```

## Arguments

- hc:

  An `hclust` object from [`cluster_trackers()`](cluster_trackers.md).

- strip_prefix:

  Whether to strip everything up to the last `" - "` separator from
  labels (so `"Symptoms - Brain Fog"` becomes `"Brain Fog"`). Defaults
  to `TRUE`.

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_clusters(cluster_trackers(visible_matrix(v)))
```
