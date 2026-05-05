#' Plot tracker volume by category
#'
#' Bar chart of [category_counts()] output. Categories are ordered by
#' count.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param exclude_funcap Whether to drop categories starting with `"Funcap"`.
#'
#' @return A `ggplot` object.
#' @examples
#' plot_category_counts(prepare_visible(visible_data))
#' @export
plot_category_counts <- function(visible, exclude_funcap = TRUE) {
  cats <- category_counts(visible, exclude_funcap = exclude_funcap)
  cats$category <- factor(cats$category, levels = rev(cats$category))
  ggplot(cats, aes(x = n, y = category)) +
    geom_col() +
    labs(
      x = "Observations",
      y = NULL,
      title = "Tracker volume by category"
    )
}

#' Plot the stability calendar
#'
#' Tile chart of daily Stability Score laid out as a wall calendar (one
#' row per weekday).
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param week_start Integer day the week starts on (1 = Monday).
#'
#' @return A `ggplot` object.
#' @examples
#' plot_stability_calendar(prepare_visible(visible_data))
#' @export
plot_stability_calendar <- function(visible, week_start = 1L) {
  cal <- stability_calendar(visible, week_start = week_start)
  ggplot(
    cal,
    aes(x = week_start, y = wday, fill = value)
  ) +
    geom_tile(colour = "white", linewidth = 0.4) +
    scale_y_discrete(limits = rev) +
    scale_x_date(date_breaks = "1 month", date_labels = "%b %Y") +
    labs(
      x = NULL,
      y = NULL,
      fill = "Stability",
      title = "Stability Score across your timeline"
    )
}

#' Plot trends over time for the core measurements
#'
#' Faceted scatter + smoothing curve for each of the requested trackers.
#' Optionally overlays the "best" and "worst" stretches from
#' [stability_stretches()] as shaded rectangles.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Character vector of trackers to facet over. Defaults
#'   to the three core measurements.
#' @param stretches Optional list from [stability_stretches()] to overlay
#'   as shaded bands.
#'
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_trends(v, stretches = stability_stretches(v))
#' @export
plot_trends <- function(
  visible,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  stretches = NULL
) {
  require_visible(visible)
  obs <- visible$observations
  obs <- obs[obs$tracker %in% trackers & !is.na(obs$value), , drop = FALSE]
  obs$tracker <- factor(obs$tracker, levels = trackers)

  layers <- list()
  if (!is.null(stretches)) {
    if (!is.null(stretches$best)) {
      layers <- c(
        layers,
        list(annotate(
          "rect",
          xmin = stretches$best$start,
          xmax = stretches$best$end,
          ymin = -Inf,
          ymax = Inf,
          alpha = 0.18,
          fill = "#3F5E45"
        ))
      )
    }
    if (!is.null(stretches$worst)) {
      layers <- c(
        layers,
        list(annotate(
          "rect",
          xmin = stretches$worst$start,
          xmax = stretches$worst$end,
          ymin = -Inf,
          ymax = Inf,
          alpha = 0.18,
          fill = "#8E3A4A"
        ))
      )
    }
  }

  ggplot(obs, aes(x = odate, y = value)) +
    layers +
    geom_point(alpha = 0.3) +
    geom_smooth(method = "loess", formula = y ~ x, se = TRUE) +
    facet_wrap(~tracker, scales = "free_y", ncol = 1) +
    labs(
      x = NULL,
      y = NULL,
      title = "Core measurements over time"
    )
}

#' Plot daily symptom burden
#'
#' Scatter of [daily_burden()] with a horizontal zero line and a smoothed
#' trend.
#'
#' @param burden Data frame from [daily_burden()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_burden(daily_burden(visible_matrix(v)))
#' @export
plot_burden <- function(burden) {
  if (nrow(burden) == 0L) {
    stop("`burden` is empty.", call. = FALSE)
  }
  ggplot(burden, aes(x = odate, y = burden)) +
    geom_hline(yintercept = 0, linewidth = 0.4) +
    geom_point(alpha = 0.4, size = 0.9) +
    geom_smooth(method = "loess", formula = y ~ x, se = TRUE) +
    labs(
      x = NULL,
      y = "Distance from typical",
      title = "Daily symptom burden over time"
    )
}

#' Plot detected change points
#'
#' Faceted line chart of the daily mean for each requested tracker, with
#' dashed vertical lines and date labels at every detected change point.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param change_points Data frame from [detect_change_points()]. If
#'   `NULL`, computed automatically.
#' @param trackers Trackers to facet over. Defaults to the three core
#'   measurements.
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_change_points(v)
#' @export
plot_change_points <- function(
  visible,
  change_points = NULL,
  trackers = c("HR Variability", "Resting HR", "Stability Score")
) {
  require_visible(visible)
  if (is.null(change_points)) {
    change_points <- detect_change_points(visible, trackers = trackers)
  }

  obs <- visible$observations
  obs <- obs[obs$tracker %in% trackers & !is.na(obs$value), , drop = FALSE]
  daily <- aggregate(value ~ tracker + odate, obs, mean)
  daily$tracker <- factor(daily$tracker, levels = trackers)

  p <- ggplot(daily, aes(x = odate, y = value)) +
    geom_point(alpha = 0.45, size = 0.9) +
    geom_smooth(method = "loess", formula = y ~ x, se = FALSE) +
    facet_wrap(~tracker, scales = "free_y", ncol = 1) +
    labs(
      x = NULL,
      y = NULL,
      title = "Moments your baseline shifted"
    )

  if (nrow(change_points) > 0L) {
    cp <- change_points
    cp$tracker <- factor(cp$tracker, levels = trackers)
    cp$label <- format(cp$odate, "%d %b %Y")
    p <- p +
      geom_vline(
        data = cp,
        aes(xintercept = odate),
        linetype = "dashed",
        linewidth = 0.5
      ) +
      geom_label(
        data = cp,
        aes(x = odate, y = value, label = label),
        size = 2.8,
        hjust = -0.05,
        vjust = 0
      )
  }
  p
}
