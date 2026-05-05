# Plot detected change points

Faceted line chart of the daily mean for each requested tracker, with
dashed vertical lines and date labels at every detected change point.

## Usage

``` r
plot_change_points(
  visible,
  change_points = NULL,
  trackers = c("HR Variability", "Resting HR", "Stability Score")
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- change_points:

  Data frame from [`detect_change_points()`](detect_change_points.md).
  If `NULL`, computed automatically.

- trackers:

  Trackers to facet over. Defaults to the three core measurements.

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_change_points(v)
```
