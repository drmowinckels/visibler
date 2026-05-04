#' Recovery trajectories around anomaly days
#'
#' For every "anomaly day" (a day where many trackers were unusually high
#' or low at once), aligns the next `horizon` days side by side and
#' averages each tracker's distance from its typical value. Resting HR is
#' inverted so that "down" always means worse than usual across trackers.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param mat Matrix from [visible_matrix()] used to detect anomalies. If
#'   `NULL`, computed automatically.
#' @param trackers Outcome trackers to follow after each anomaly. Defaults
#'   to `c("HR Variability", "Resting HR", "Stability Score")`.
#' @param horizon Days after each anomaly to track. Defaults to 14.
#' @param sd_threshold Per-tracker absolute z-score above which a tracker
#'   counts as "spiking" on a given day. Defaults to 2.
#' @param min_spikes Minimum trackers that must spike together for a day
#'   to be flagged as anomalous. If `NULL`, defaults to
#'   `max(3, ceiling(0.10 * ncol(mat)))`.
#' @param min_n Minimum overlapping observations required at each lag.
#'   Defaults to 2.
#' @param invert_trackers Trackers whose z-scores should be sign-flipped so
#'   that lower-than-usual is "worse". Defaults to `"Resting HR"`.
#' @param window_recent Whether to restrict anomaly dates to
#'   `visible$recent_cutoff` onwards. Defaults to `TRUE`.
#'
#' @return A data frame with columns `tracker`, `days_after`, `mean_z`
#'   (mean z-score, "down = worse"), `se`, `n`. Empty if fewer than three
#'   anomaly days are detected.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' recovery_trajectory(v)
#'
#' @export
recovery_trajectory <- function(
  visible,
  mat = NULL,
  trackers = c("HR Variability", "Resting HR", "Stability Score"),
  horizon = 14L,
  sd_threshold = 2,
  min_spikes = NULL,
  min_n = 2L,
  invert_trackers = "Resting HR",
  window_recent = TRUE
) {
  require_visible(visible)
  if (is.null(mat)) {
    mat <- visible_matrix(visible)
  }
  if (ncol(mat) < 5L) {
    return(empty_recovery())
  }

  anomalies <- anomaly_days(
    mat,
    sd_threshold = sd_threshold,
    min_spikes = min_spikes
  )
  if (window_recent) {
    anomalies <- anomalies[
      anomalies$odate >= visible$recent_cutoff,
      ,
      drop = FALSE
    ]
  }
  if (nrow(anomalies) < 3L) {
    return(empty_recovery())
  }

  obs <- visible$observations
  available <- intersect(trackers, unique(obs$tracker))
  if (length(available) == 0L) {
    return(empty_recovery())
  }
  obs <- obs[obs$tracker %in% available & !is.na(obs$value), , drop = FALSE]
  daily <- aggregate(value ~ tracker + odate, obs, mean)

  parts <- lapply(split(daily, daily$tracker), function(df) {
    m <- mean(df$value, na.rm = TRUE)
    s <- stats::sd(df$value, na.rm = TRUE)
    z <- if (is.na(s) || s == 0) rep(0, nrow(df)) else (df$value - m) / s
    if (df$tracker[1L] %in% invert_trackers) {
      z <- -z
    }
    data.frame(
      odate = df$odate,
      tracker = df$tracker,
      z = z,
      stringsAsFactors = FALSE
    )
  })
  scored <- do.call(rbind, parts)

  grid <- expand.grid(
    anomaly = anomalies$odate,
    days_after = seq.int(0L, horizon),
    tracker = available,
    stringsAsFactors = FALSE
  )
  grid$odate <- grid$anomaly + grid$days_after
  traj <- merge(grid, scored, by = c("odate", "tracker"), all.x = TRUE)

  out_parts <- lapply(
    split(traj, list(traj$tracker, traj$days_after), drop = TRUE),
    function(df) {
      n <- sum(!is.na(df$z))
      if (n < min_n) {
        return(NULL)
      }
      data.frame(
        tracker = df$tracker[1L],
        days_after = df$days_after[1L],
        mean_z = mean(df$z, na.rm = TRUE),
        se = stats::sd(df$z, na.rm = TRUE) / sqrt(n),
        n = n,
        stringsAsFactors = FALSE
      )
    }
  )
  out_parts <- out_parts[!vapply(out_parts, is.null, logical(1L))]
  if (length(out_parts) == 0L) {
    return(empty_recovery())
  }
  out <- do.call(rbind, out_parts)
  out <- out[order(out$tracker, out$days_after), , drop = FALSE]
  rownames(out) <- NULL
  out
}

empty_recovery <- function() {
  data.frame(
    tracker = character(),
    days_after = integer(),
    mean_z = numeric(),
    se = numeric(),
    n = integer(),
    stringsAsFactors = FALSE
  )
}
