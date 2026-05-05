# Plot the stability calendar

Tile chart of daily Stability Score laid out as a wall calendar (one row
per weekday).

## Usage

``` r
plot_stability_calendar(visible, week_start = 1L)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- week_start:

  Integer day the week starts on (1 = Monday).

## Value

A `ggplot` object.

## Examples

``` r
plot_stability_calendar(prepare_visible(visible_data))
```
