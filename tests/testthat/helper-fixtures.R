load_sample_visible <- local({
  cache <- NULL
  function() {
    if (is.null(cache)) {
      cache <<- prepare_visible(visible_data)
    }
    cache
  }
})

load_sample_matrix <- local({
  cache <- NULL
  function() {
    if (is.null(cache)) {
      cache <<- visible_matrix(load_sample_visible())
    }
    cache
  }
})

tiny_csv_text <- function() {
  paste(
    "observation_date,tracker_name,tracker_category,observation_value",
    "2024-01-01,Stability Score,Symptoms,3",
    "2024-01-01,HR Variability,Measurement,55",
    "2024-01-01,Note,Note,Tired today",
    "2024-01-02,Stability Score,Symptoms,4",
    "2024-01-02,HRV,Measurement,60",
    sep = "\n"
  )
}

singleyear_csv_text <- function() {
  start <- as.Date("2024-01-01")
  dates <- format(seq.Date(start, start + 100L, by = "day"))
  paste(
    c(
      "observation_date,tracker_name,tracker_category,observation_value",
      sprintf(
        "%s,Stability Score,Symptoms,%d",
        dates,
        sample(1:5, length(dates), replace = TRUE)
      )
    ),
    collapse = "\n"
  )
}
