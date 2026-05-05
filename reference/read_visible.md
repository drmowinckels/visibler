# Read a Visible app CSV export

Reads the CSV exported from the Visible app (Settings -\> Export Data).
Either a file path or the raw text of the file may be supplied.

## Usage

``` r
read_visible(path = NULL, text = NULL)
```

## Arguments

- path:

  Path to the `visible.csv` file. Mutually exclusive with `text`.

- text:

  A character scalar with the full contents of the CSV. Useful when the
  file has already been read into memory (e.g. in a WebR session from a
  browser file picker).

## Value

A data frame with the trimmed column names from the export. The four
columns required downstream are `observation_date`, `tracker_name`,
`tracker_category` and `observation_value`.

## Examples

``` r
csv_text <- paste(
  "observation_date,tracker_name,tracker_category,observation_value",
  "2024-01-01,Stability Score,Measurement,3",
  "2024-01-01,HRV,Measurement,55",
  "2024-01-02,Stability Score,Measurement,4",
  sep = "\n"
)
read_visible(text = csv_text)
#>   observation_date    tracker_name tracker_category observation_value
#> 1       2024-01-01 Stability Score      Measurement                 3
#> 2       2024-01-01             HRV      Measurement                55
#> 3       2024-01-02 Stability Score      Measurement                 4
```
