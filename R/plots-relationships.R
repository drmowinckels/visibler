#' Plot the tracker correlation matrix
#'
#' Heatmap of [tracker_correlations()] output.
#'
#' @param cm Correlation matrix from [tracker_correlations()] (with `NA`
#'   on the diagonal).
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' plot_correlations(tracker_correlations(m))
#' @export
plot_correlations <- function(cm) {
  if (!is.matrix(cm) || nrow(cm) == 0L) {
    cli::cli_abort("{.arg cm} must be a non-empty correlation matrix.")
  }
  df <- data.frame(
    var1 = factor(rownames(cm)[row(cm)], levels = rownames(cm)),
    var2 = factor(colnames(cm)[col(cm)], levels = rownames(cm)),
    r = as.vector(cm)
  )
  ggplot(df, aes(var1, var2, fill = r)) +
    geom_tile() +
    scale_fill_gradient2(
      limits = c(-1, 1),
      midpoint = 0,
      name = "r"
    ) +
    coord_equal() +
    labs(
      x = NULL,
      y = NULL,
      title = "Which trackers move together?"
    ) +
    theme(
      axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1)
    )
}

#' Plot the tracker dendrogram
#'
#' Dendrogram of [cluster_trackers()] output.
#'
#' @param hc An `hclust` object from [cluster_trackers()].
#' @param strip_prefix Whether to strip everything up to the last
#'   `" - "` separator from labels (so `"Symptoms - Brain Fog"` becomes
#'   `"Brain Fog"`). Defaults to `TRUE`.
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_clusters(cluster_trackers(visible_matrix(v)))
#' @export
plot_clusters <- function(hc, strip_prefix = TRUE) {
  if (!inherits(hc, "hclust")) {
    cli::cli_abort("{.arg hc} must be an {.cls hclust} object.")
  }
  ddata <- ggdendro::dendro_data(hc, type = "rectangle")
  seg <- ggdendro::segment(ddata)
  lab <- ggdendro::label(ddata)
  if (isTRUE(strip_prefix)) {
    lab$label <- sub("^.* - ", "", as.character(lab$label))
  }
  ggplot() +
    geom_segment(
      data = seg,
      aes(x = x, y = y, xend = xend, yend = yend),
      linewidth = 0.4
    ) +
    geom_text(
      data = lab,
      aes(x = x, y = y, label = label),
      hjust = 0,
      nudge_y = -0.02,
      size = 3.2
    ) +
    coord_flip(clip = "off") +
    scale_y_reverse(expand = expansion(mult = c(0.02, 0.45))) +
    scale_x_continuous(expand = expansion(add = 0.6)) +
    labs(
      x = NULL,
      y = NULL,
      title = "Trackers that travel together"
    ) +
    theme(
      panel.grid = element_blank(),
      axis.text = element_blank(),
      axis.ticks = element_blank()
    )
}

#' Plot a two-tracker comparison
#'
#' Returns the overlay (z-scored time series for both trackers) and the
#' cross-correlation function as a stacked **patchwork** composition.
#'
#' @param compare Result of [compare_trackers()].
#' @param a,b Tracker names corresponding to the comparison. Used purely
#'   for axis labelling. If `NULL` (default), inferred from `compare$paired`.
#' @return A `patchwork` object (a `ggplot` subclass).
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_compare(compare_trackers(v, "HR Variability", "Stability Score"))
#' @export
plot_compare <- function(compare, a = NULL, b = NULL) {
  if (is.null(a) || is.null(b)) {
    nm <- setdiff(names(compare$paired), "odate")
    if (length(nm) >= 2L) {
      if (is.null(a)) {
        a <- nm[1L]
      }
      if (is.null(b)) b <- nm[2L]
    }
  }
  overlay <- ggplot(
    compare$scaled,
    aes(x = odate, y = z, colour = tracker)
  ) +
    geom_hline(yintercept = 0, linewidth = 0.3) +
    geom_line(alpha = 0.55, linewidth = 0.5) +
    geom_smooth(method = "loess", formula = y ~ x, se = FALSE) +
    labs(
      x = NULL,
      y = "Distance from each tracker's typical value",
      title = sprintf("%s vs %s", a, b),
      colour = NULL
    )

  ccf <- ggplot(
    compare$ccf,
    aes(x = lag, y = r)
  ) +
    geom_hline(yintercept = 0, linewidth = 0.3) +
    geom_segment(
      aes(xend = lag, yend = 0),
      linewidth = 0.5
    ) +
    geom_point(size = 2) +
    labs(
      x = sprintf("Days of shift (negative = %s tends to lead)", a),
      y = "Cross-correlation",
      title = "Does one tracker lead the other?"
    )

  patchwork::wrap_plots(overlay, ccf, ncol = 1, heights = c(2, 1))
}

#' Plot a multi-tracker overlay
#'
#' Z-scored line chart of [tracker_overlay()] output, optionally
#' faceted so each tracker gets its own panel.
#'
#' @param overlay Result of [tracker_overlay()].
#' @param facet Whether to facet by tracker (one panel each) instead of
#'   overlaying on a single plot. Defaults to `FALSE`.
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' ov <- tracker_overlay(
#'   v,
#'   c("HR Variability", "Resting HR", "Stability Score")
#' )
#' plot_overlay(ov)
#' @export
plot_overlay <- function(overlay, facet = FALSE) {
  if (nrow(overlay$scaled) == 0L) {
    cli::cli_abort("{.arg overlay} is empty.")
  }
  p <- ggplot(
    overlay$scaled,
    aes(x = odate, y = z, colour = tracker)
  ) +
    geom_hline(yintercept = 0, linewidth = 0.3) +
    geom_line(alpha = 0.55, linewidth = 0.5) +
    geom_smooth(method = "loess", formula = y ~ x, se = FALSE) +
    labs(
      x = NULL,
      y = "Distance from each tracker's typical value",
      title = "Trackers on a shared timeline",
      colour = NULL
    )
  if (isTRUE(facet)) {
    return(p + facet_wrap(~tracker, ncol = 1, scales = "free_y"))
  }
  p
}

#' Plot anomaly days
#'
#' Bar chart of [anomaly_days()] output, with flagged days highlighted
#' and a horizontal threshold line.
#'
#' @param anomalies Data frame from [anomaly_days()].
#' @return A `ggplot` object.
#' @examples
#' v <- prepare_visible(visible_data)
#' plot_anomalies(anomaly_days(visible_matrix(v)))
#' @export
plot_anomalies <- function(anomalies) {
  if (nrow(anomalies) == 0L) {
    cli::cli_abort("{.arg anomalies} is empty.")
  }
  threshold <- attr(anomalies, "min_spikes")
  ggplot(
    anomalies,
    aes(x = odate, y = n_spikes, fill = flag)
  ) +
    geom_col(width = 0.9) +
    geom_hline(
      yintercept = threshold,
      linetype = "dashed",
      linewidth = 0.4
    ) +
    scale_fill_manual(
      values = c(`TRUE` = "#8E3A4A", `FALSE` = "grey60"),
      guide = "none"
    ) +
    scale_x_date(date_breaks = "1 month", date_labels = "%b %Y") +
    labs(
      x = NULL,
      y = "Trackers behaving unusually",
      title = "Days where many trackers were off at once"
    )
}
