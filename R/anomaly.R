#' Anomaly days
#'
#' Counts how many trackers were unusually far from their typical value on
#' each day, and flags days where the count exceeds a threshold.
#'
#' Trackers are z-scored across the full date range. A tracker "spikes" on
#' a day when its absolute z-score exceeds `sd_threshold`. A day is flagged
#' when at least `min_spikes` trackers spike at once.
#'
#' @param mat Numeric matrix from [visible_matrix()].
#' @param min_logged Minimum trackers that must be logged on a day for it
#'   to be eligible. Defaults to 5.
#' @param sd_threshold Absolute z-score above which a tracker is considered
#'   "spiking". Defaults to 2.
#' @param min_spikes Minimum simultaneously-spiking trackers to flag a day.
#'   If `NULL`, defaults to `max(3, ceiling(0.10 * ncol(mat)))`.
#'
#' @return A data frame with columns `odate`, `n_spikes`, `n_logged`,
#'   `flag` (logical). Each tracker's z-score on each day is attached as
#'   the matrix attribute `"z"`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 5L) head(anomaly_days(m))
#'
#' @export
anomaly_days <- function(
  mat,
  min_logged = 5L,
  sd_threshold = 2,
  min_spikes = NULL
) {
  if (!is.matrix(mat) || ncol(mat) == 0L) {
    return(empty_anomaly())
  }
  z <- z_scale_columns(mat)
  if (is.null(min_spikes)) {
    min_spikes <- max(3L, as.integer(ceiling(0.10 * ncol(mat))))
  }
  spikes <- abs(z) > sd_threshold
  spikes[is.na(spikes)] <- FALSE
  spike_count <- rowSums(spikes)

  out <- data.frame(
    odate = as.Date(rownames(mat)),
    n_spikes = as.integer(spike_count),
    n_logged = as.integer(rowSums(!is.na(mat)))
  )
  out <- out[out$n_logged >= min_logged, , drop = FALSE]
  out$flag <- out$n_spikes >= min_spikes
  rownames(out) <- NULL
  attr(out, "z") <- z
  attr(out, "min_spikes") <- as.integer(min_spikes)
  out
}

empty_anomaly <- function() {
  out <- data.frame(
    odate = as.Date(character()),
    n_spikes = integer(),
    n_logged = integer(),
    flag = logical()
  )
  attr(out, "z") <- matrix(numeric(), 0L, 0L)
  attr(out, "min_spikes") <- 0L
  out
}
