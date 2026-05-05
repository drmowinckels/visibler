#' Plot cycle-aligned tracker means
#'
#' Faceted line + ribbon chart of [cycle_summary()] output, with optional
#' phase bands and an ovulation marker from [cycle_phases()].
#'
#' @param cycle_summary Data frame from [cycle_summary()].
#' @param show_phases Whether to overlay the textbook phase bands.
#'   Defaults to `TRUE`.
#' @param show_ovulation Whether to draw the ovulation marker.
#'   Defaults to `TRUE`.
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_cycle_summary(cycle_summary(v))
#' @export
plot_cycle_summary <- function(
  cycle_summary,
  show_phases = TRUE,
  show_ovulation = TRUE
) {
  if (nrow(cycle_summary) == 0L) {
    cli::cli_abort("{.arg cycle_summary} is empty - need at least 2 cycles.")
  }
  phases_info <- cycle_phases()

  layers <- list()
  if (isTRUE(show_phases)) {
    layers <- c(
      layers,
      list(
        geom_rect(
          data = phases_info$phases,
          aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf, fill = phase),
          inherit.aes = FALSE,
          alpha = 0.15
        )
      )
    )
  }
  if (isTRUE(show_ovulation)) {
    layers <- c(
      layers,
      list(
        geom_vline(
          xintercept = phases_info$ovulation_day,
          linetype = "dotted",
          linewidth = 0.6
        )
      )
    )
  }

  ggplot(
    cycle_summary,
    aes(x = cycle_day, y = mean)
  ) +
    layers +
    geom_ribbon(
      aes(ymin = mean - se, ymax = mean + se),
      alpha = 0.25,
      fill = "grey50"
    ) +
    geom_line(linewidth = 1) +
    geom_point(size = 1.2) +
    facet_wrap(~tracker, scales = "free_y", ncol = 1) +
    scale_x_continuous(breaks = c(1, 7, 14, 21, 28)) +
    scale_fill_brewer(palette = "Set2", guide = "none") +
    labs(
      x = "Day of cycle (1 = first day of bleed)",
      y = NULL,
      title = "Symptoms across the menstrual cycle"
    )
}

#' Plot Funcap functional capacity
#'
#' Faceted line + smoothing chart for each Funcap domain, ordered by
#' recent mean (most-limited first).
#'
#' @param funcap Data frame from [funcap_daily()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_funcap(funcap_daily(v))
#' @export
plot_funcap <- function(funcap) {
  if (nrow(funcap) == 0L) {
    cli::cli_abort("{.arg funcap} is empty - no Funcap entries available.")
  }
  ggplot(
    funcap,
    aes(x = odate, y = value)
  ) +
    geom_point(alpha = 0.3, size = 0.9) +
    geom_smooth(method = "loess", formula = y ~ x, se = TRUE) +
    facet_wrap(~domain, scales = "free_y", ncol = 3) +
    labs(
      x = NULL,
      y = "Daily mean limit",
      title = "Functional capacity by domain"
    )
}
