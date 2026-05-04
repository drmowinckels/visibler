#' Plot PEM lag correlations
#'
#' Faceted bar chart of [pem_lag_correlations()] output. The bar with the
#' largest absolute correlation per tracker is highlighted.
#'
#' @param pem Data frame from [pem_lag_correlations()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_pem(pem_lag_correlations(v))
#' @export
plot_pem <- function(pem) {
  if (nrow(pem) == 0L) {
    stop("`pem` is empty - no usable lag correlations.", call. = FALSE)
  }
  pem$best <- FALSE
  for (tr in unique(pem$tracker)) {
    idx <- which(pem$tracker == tr)
    pem$best[idx[which.max(abs(pem$r[idx]))]] <- TRUE
  }
  ggplot(
    pem,
    aes(x = factor(lag), y = r, fill = best)
  ) +
    geom_col(width = 0.75) +
    geom_hline(yintercept = 0, linewidth = 0.4) +
    facet_wrap(~tracker) +
    scale_fill_manual(
      values = c(`TRUE` = "#8E3A4A", `FALSE` = "grey60"),
      guide = "none"
    ) +
    labs(
      x = "Days after the busy day",
      y = "Relationship with stability",
      title = "When does today's exertion show up in your body?"
    )
}

#' Plot the personal exertion envelope
#'
#' Dot + error-bar chart of [exertion_envelope()] output, oriented so that
#' busier days sit higher.
#'
#' @param envelope Data frame from [exertion_envelope()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_envelope(exertion_envelope(v))
#' @export
plot_envelope <- function(envelope) {
  if (nrow(envelope) == 0L) {
    stop("`envelope` is empty.", call. = FALSE)
  }
  envelope$ex_bin <- factor(
    envelope$ex_bin,
    levels = rev(levels(envelope$ex_bin))
  )
  ggplot(
    envelope,
    aes(x = mean_stab, y = ex_bin)
  ) +
    geom_errorbar(
      aes(xmin = pmax(1, mean_stab - se), xmax = pmin(5, mean_stab + se)),
      width = 0.18,
      orientation = "y"
    ) +
    geom_point(size = 4) +
    geom_text(
      aes(label = sprintf("n = %d", n)),
      hjust = -0.3,
      nudge_x = 0.05,
      size = 3.2
    ) +
    scale_x_continuous(limits = c(1, 5.6), breaks = 1:5) +
    coord_cartesian(clip = "off") +
    labs(
      x = "Tomorrow's stability score",
      y = NULL,
      title = "Stability the day after, by how busy today was"
    )
}

#' Plot rolling pacing score
#'
#' Filled-area chart of [pacing_score()] output, with positive ("resting")
#' and negative ("pushing") regions filled separately.
#'
#' @param pacing Data frame from [pacing_score()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_pacing(pacing_score(v))
#' @export
plot_pacing <- function(pacing) {
  if (nrow(pacing) == 0L) {
    stop("`pacing` is empty.", call. = FALSE)
  }
  df <- pacing[!is.na(pacing$pacing), , drop = FALSE]
  df$above <- pmax(df$pacing, 0)
  df$below <- pmin(df$pacing, 0)
  ggplot(df, aes(x = odate)) +
    geom_hline(yintercept = 0, linewidth = 0.4) +
    geom_hline(
      yintercept = c(-0.5, 0.5),
      linetype = "dotted",
      linewidth = 0.3
    ) +
    geom_ribbon(
      aes(ymin = 0, ymax = above),
      fill = "#3F5E45",
      alpha = 0.55
    ) +
    geom_ribbon(
      aes(ymin = below, ymax = 0),
      fill = "#8E3A4A",
      alpha = 0.55
    ) +
    geom_line(
      aes(y = pacing),
      linewidth = 0.4
    ) +
    labs(
      x = NULL,
      y = "Pacing score (capacity - load)",
      title = "How well have you been pacing?"
    )
}

#' Plot crash episodes
#'
#' Lollipop chart of [crash_episodes()] output, coloured by severity.
#'
#' @param crashes Data frame from [crash_episodes()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_crashes(crash_episodes(v))
#' @export
plot_crashes <- function(crashes) {
  if (nrow(crashes) == 0L) {
    stop("`crashes` is empty.", call. = FALSE)
  }
  ggplot(
    crashes,
    aes(x = start, y = length, colour = severity)
  ) +
    geom_segment(
      aes(xend = start, yend = 0),
      linewidth = 0.6
    ) +
    geom_point(size = 2.4) +
    labs(
      x = NULL,
      y = "Episode length (days)",
      colour = NULL,
      title = "Crash episodes by length"
    )
}

#' Plot recovery trajectories
#'
#' Line + ribbon chart of [recovery_trajectory()] output. All lines are
#' oriented so that "down" means worse than usual.
#'
#' @param recovery Data frame from [recovery_trajectory()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_recovery(recovery_trajectory(v))
#' @export
plot_recovery <- function(recovery) {
  if (nrow(recovery) == 0L) {
    stop("`recovery` is empty.", call. = FALSE)
  }
  ggplot(
    recovery,
    aes(x = days_after, y = mean_z, colour = tracker, fill = tracker)
  ) +
    geom_hline(yintercept = 0, linewidth = 0.4) +
    geom_vline(
      xintercept = 0,
      linetype = "dotted",
      linewidth = 0.4
    ) +
    geom_ribbon(
      aes(ymin = mean_z - se, ymax = mean_z + se),
      colour = NA,
      alpha = 0.18
    ) +
    geom_line(linewidth = 1) +
    geom_point(size = 1.6) +
    scale_x_continuous(breaks = seq(0, 14, 2)) +
    labs(
      x = "Days after a hard day",
      y = "Distance from typical (down = worse)",
      title = "How long does it take to bounce back?",
      colour = NULL,
      fill = NULL
    )
}
