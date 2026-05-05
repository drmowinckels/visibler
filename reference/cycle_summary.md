# Tracker means across the menstrual cycle

Aligns each cycle on day 1 (first day of bleeding) and averages tracker
values across all cycles for each cycle day.

## Usage

``` r
cycle_summary(
  visible,
  cycles = NULL,
  trackers = c("Stability Score", "HR Variability"),
  max_day = 35L,
  min_n = 2L
)
```

## Arguments

- visible:

  A `visible` object from [`prepare_visible()`](prepare_visible.md).

- cycles:

  A data frame from [`detect_cycles()`](detect_cycles.md). If `NULL`,
  computed automatically.

- trackers:

  Character vector of trackers to summarise. Defaults to
  `c("Stability Score", "HR Variability")`.

- max_day:

  Cap on cycle day (later days have very few observations). Defaults to
  35.

- min_n:

  Minimum observations required per cycle day to retain a row. Defaults
  to 2.

## Value

A data frame with columns `tracker`, `cycle_day`, `n`, `mean`, `se`
(standard error). Empty data frame if fewer than two cycles are
available.

## Examples

``` r
v <- prepare_visible(visible_data)
cycle_summary(v)
#>            tracker cycle_day  n      mean        se
#> 1   HR Variability         1 39 53.410256 0.9181907
#> 2   HR Variability         2 37 53.216216 1.1137518
#> 3   HR Variability         3 38 51.184211 1.0792596
#> 4   HR Variability         4 38 51.815789 0.9465482
#> 5   HR Variability         5 36 52.944444 1.1519097
#> 6   HR Variability         6 35 53.085714 1.1371285
#> 7   HR Variability         7 37 53.864865 1.1606422
#> 8   HR Variability         8 35 52.200000 1.1074993
#> 9   HR Variability         9 34 52.705882 1.0031407
#> 10  HR Variability        10 36 53.027778 0.9795416
#> 11  HR Variability        11 36 52.361111 1.0367476
#> 12  HR Variability        12 36 52.944444 1.1690075
#> 13  HR Variability        13 37 53.513514 0.9150244
#> 14  HR Variability        14 35 54.314286 1.2527425
#> 15  HR Variability        15 36 52.916667 1.0136959
#> 16  HR Variability        16 35 51.942857 1.1916678
#> 17  HR Variability        17 38 51.447368 0.9135439
#> 18  HR Variability        18 32 54.187500 1.2226339
#> 19  HR Variability        19 37 52.405405 1.0291980
#> 20  HR Variability        20 34 54.794118 1.3255876
#> 21  HR Variability        21 38 53.500000 0.8680761
#> 22  HR Variability        22 38 54.000000 0.9360794
#> 23  HR Variability        23 36 52.722222 1.0378634
#> 24  HR Variability        24 35 53.771429 1.3093624
#> 25  HR Variability        25 38 52.815789 1.0327877
#> 26  HR Variability        26 38 53.868421 1.0682080
#> 27  HR Variability        27 35 55.114286 0.9972832
#> 28  HR Variability        28 33 56.515152 0.9644448
#> 29 Stability Score         1 39  2.410256 0.1310085
#> 30 Stability Score         2 37  2.378378 0.1518225
#> 31 Stability Score         3 38  2.500000 0.1496796
#> 32 Stability Score         4 38  2.421053 0.1583682
#> 33 Stability Score         5 36  2.361111 0.1388889
#> 34 Stability Score         6 35  2.485714 0.1441954
#> 35 Stability Score         7 37  2.540541 0.1480331
#> 36 Stability Score         8 35  2.342857 0.1687465
#> 37 Stability Score         9 34  2.294118 0.1552952
#> 38 Stability Score        10 36  2.500000 0.1351072
#> 39 Stability Score        11 36  2.361111 0.1269469
#> 40 Stability Score        12 36  2.333333 0.1321375
#> 41 Stability Score        13 37  2.567568 0.1196877
#> 42 Stability Score        14 35  2.685714 0.1575625
#> 43 Stability Score        15 36  2.416667 0.1283287
#> 44 Stability Score        16 35  2.171429 0.1664544
#> 45 Stability Score        17 38  2.500000 0.1346720
#> 46 Stability Score        18 32  2.500000 0.1739021
#> 47 Stability Score        19 37  2.513514 0.1481701
#> 48 Stability Score        20 34  2.617647 0.1580558
#> 49 Stability Score        21 38  2.657895 0.1266502
#> 50 Stability Score        22 38  2.473684 0.1447853
#> 51 Stability Score        23 36  2.500000 0.1463850
#> 52 Stability Score        24 35  2.457143 0.1707269
#> 53 Stability Score        25 38  2.473684 0.1632565
#> 54 Stability Score        26 38  2.605263 0.1335556
#> 55 Stability Score        27 35  2.714286 0.1453563
#> 56 Stability Score        28 33  2.787879 0.1727539
```
