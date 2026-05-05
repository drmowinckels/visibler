# Plot the personal exertion envelope

Dot + error-bar chart of [`exertion_envelope()`](exertion_envelope.md)
output, oriented so that busier days sit higher.

## Usage

``` r
plot_envelope(envelope)
```

## Arguments

- envelope:

  Data frame from [`exertion_envelope()`](exertion_envelope.md).

## Value

A `ggplot` object.

## Examples

``` r
v <- prepare_visible(visible_data)
plot_envelope(exertion_envelope(v))
```
