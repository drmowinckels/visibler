#' Plot a single-tracker detail panel
#'
#' Three views of one tracker -- trend over time, distribution, and
#' day-of-week -- composed into one figure with **patchwork**.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param tracker Tracker name to summarise.
#' @return A `patchwork` object (a `ggplot` subclass).
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_tracker(v, "Stability Score")
#' @export
plot_tracker <- function(visible, tracker) {
  td <- tracker_summary(visible, tracker)
  panels <- if (td$is_binary) binary_panels(td) else numeric_panels(td)
  patchwork::wrap_plots(
    panels$trend,
    panels$dist,
    panels$wday,
    design = "AAA\nBCC"
  ) +
    patchwork::plot_annotation(title = tracker)
}

binary_panels <- function(td) {
  td$dist$value <- factor(
    td$dist$value,
    levels = c(0, 1),
    labels = c("Absent", "Present")
  )
  list(
    trend = ggplot(td$trend, aes(x = week, y = rate)) +
      geom_col() +
      geom_smooth(method = "loess", formula = y ~ x, se = FALSE) +
      labs(x = NULL, y = "% positive", title = "Weekly positive rate"),
    dist = ggplot(td$dist, aes(x = value, y = n)) +
      geom_col() +
      labs(x = NULL, y = "Days", title = "Counts"),
    wday = ggplot(td$weekday, aes(x = wday, y = rate)) +
      geom_col() +
      labs(x = NULL, y = "% positive", title = "By day of week")
  )
}

numeric_panels <- function(td) {
  list(
    trend = ggplot(td$trend, aes(x = odate, y = value)) +
      geom_point(alpha = 0.5, size = 1.2) +
      geom_smooth(method = "loess", formula = y ~ x, se = TRUE) +
      labs(x = NULL, y = NULL, title = "Trend over time"),
    dist = ggplot(td$dist, aes(x = value)) +
      geom_histogram(bins = 15, colour = "white") +
      labs(x = NULL, y = "Days", title = "Distribution"),
    wday = ggplot(td$weekday, aes(x = wday, y = value)) +
      geom_boxplot() +
      labs(x = NULL, y = NULL, title = "By day of week")
  )
}
