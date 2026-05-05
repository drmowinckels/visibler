# Plot trends over time for the core measurements

Faceted scatter + smoothing curve for each of the requested trackers.
Optionally overlays the "best" and "worst" stretches from
[`stability_stretches()`](stability_stretches.md) as shaded rectangles.

## Usage

``` r
plot_trends(
  visible,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  stretches = NULL
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- trackers:

  Character vector of trackers to facet over. Defaults to the three core
  measurements.

- stretches:

  Optional list from [`stability_stretches()`](stability_stretches.md)
  to overlay as shaded bands.

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_trends(v, stretches = stability_stretches(v))
```
