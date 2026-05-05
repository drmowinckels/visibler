# Plot recovery trajectories

Line + ribbon chart of [`recovery_trajectory()`](recovery_trajectory.md)
output. All lines are oriented so that "down" means worse than usual.

## Usage

``` r
plot_recovery(recovery)
```

## Arguments

- recovery:

  Data frame from [`recovery_trajectory()`](recovery_trajectory.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_recovery(recovery_trajectory(v))
```
