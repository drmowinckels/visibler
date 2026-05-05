#' Detect menstrual cycles
#'
#' Detects cycles from the `Period` tracker. A cycle starts on the first
#' day of bleeding (a `Period` value > 0) and ends the day before the next
#' bleed begins (or the last logged date). Cycles shorter than `min_length`
#' or longer than `max_length` are discarded as likely incomplete or merged.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param min_length Minimum cycle length in days to retain. Defaults to 18.
#' @param max_length Maximum cycle length in days to retain. Defaults to 45.
#' @param gap_days Maximum gap (in days) between consecutive bleed days
#'   that still belongs to the same cycle. Two bleed days separated by
#'   more than `gap_days` are treated as the start of a new cycle.
#'   Defaults to 2.
#'
#' @return A data frame with columns `cycle_id`, `start`, `end`, `length`.
#'   Empty data frame if fewer than two cycles can be detected.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' detect_cycles(v)
#'
#' @export
detect_cycles <- function(
  visible,
  min_length = 18L,
  max_length = 45L,
  gap_days = 2L
) {
  require_visible(visible)
  obs <- visible$observations
  period <- obs[obs$tracker == "Period", , drop = FALSE]
  if (nrow(period) == 0L) {
    return(empty_cycles())
  }
  period$value[is.na(period$value)] <- 0
  bleed_dates <- sort(unique(period$odate[period$value > 0]))
  if (length(bleed_dates) < 2L) {
    return(empty_cycles())
  }

  starts <- bleed_dates[c(TRUE, diff(bleed_dates) > gap_days)]
  if (length(starts) < 2L) {
    return(empty_cycles())
  }

  ends <- c(starts[-1L] - 1L, max(obs$odate, na.rm = TRUE))
  cycles <- data.frame(
    start = starts,
    end = ends
  )
  cycles$length <- as.integer(cycles$end - cycles$start) + 1L
  cycles <- cycles[
    cycles$length >= min_length & cycles$length <= max_length,
    ,
    drop = FALSE
  ]
  if (nrow(cycles) < 2L) {
    return(empty_cycles())
  }
  cycles$cycle_id <- seq_len(nrow(cycles))
  cycles <- cycles[, c("cycle_id", "start", "end", "length"), drop = FALSE]
  rownames(cycles) <- NULL
  cycles
}

empty_cycles <- function() {
  data.frame(
    cycle_id = integer(),
    start = as.Date(character()),
    end = as.Date(character()),
    length = integer()
  )
}

#' Tracker means across the menstrual cycle
#'
#' Aligns each cycle on day 1 (first day of bleeding) and averages tracker
#' values across all cycles for each cycle day.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param cycles A data frame from [detect_cycles()]. If `NULL`, computed
#'   automatically.
#' @param trackers Character vector of trackers to summarise. Defaults to
#'   `c("Stability Score", "HR Variability")`.
#' @param max_day Cap on cycle day (later days have very few observations).
#'   Defaults to 35.
#' @param min_n Minimum observations required per cycle day to retain a row.
#'   Defaults to 2.
#'
#' @return A data frame with columns `tracker`, `cycle_day`, `n`, `mean`,
#'   `se` (standard error). Empty data frame if fewer than two cycles are
#'   available.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' cycle_summary(v)
#'
#' @export
cycle_summary <- function(
  visible,
  cycles = NULL,
  trackers = c("Stability Score", "HR Variability"),
  max_day = 35L,
  min_n = 2L
) {
  require_visible(visible)
  if (is.null(cycles)) {
    cycles <- detect_cycles(visible)
  }
  if (nrow(cycles) < 2L) {
    return(empty_cycle_summary())
  }

  obs <- visible$observations
  obs <- obs[obs$tracker %in% trackers & !is.na(obs$value), , drop = FALSE]
  if (nrow(obs) == 0L) {
    return(empty_cycle_summary())
  }

  daily <- aggregate(value ~ tracker + odate, obs, mean)

  idx <- findInterval(daily$odate, cycles$start)
  safe_idx <- pmax(idx, 1L)
  in_cycle <- idx >= 1L &
    idx <= nrow(cycles) &
    daily$odate <= cycles$end[safe_idx]
  daily$cycle_id <- ifelse(in_cycle, cycles$cycle_id[safe_idx], NA_integer_)
  daily$cycle_day <- ifelse(
    in_cycle,
    as.integer(daily$odate - cycles$start[safe_idx]) + 1L,
    NA_integer_
  )
  daily <- daily[
    !is.na(daily$cycle_day) & daily$cycle_day <= max_day,
    ,
    drop = FALSE
  ]
  if (nrow(daily) == 0L) {
    return(empty_cycle_summary())
  }

  parts <- lapply(
    split(daily, list(daily$tracker, daily$cycle_day), drop = TRUE),
    function(df) {
      n <- nrow(df)
      if (n < min_n) {
        return(NULL)
      }
      data.frame(
        tracker = df$tracker[1L],
        cycle_day = df$cycle_day[1L],
        n = n,
        mean = mean(df$value, na.rm = TRUE),
        se = stats::sd(df$value, na.rm = TRUE) / sqrt(n),
        stringsAsFactors = FALSE
      )
    }
  )
  parts <- parts[!vapply(parts, is.null, logical(1L))]
  if (length(parts) == 0L) {
    return(empty_cycle_summary())
  }
  out <- do.call(rbind, parts)
  out <- out[order(out$tracker, out$cycle_day), , drop = FALSE]
  rownames(out) <- NULL
  out
}

empty_cycle_summary <- function() {
  data.frame(
    tracker = character(),
    cycle_day = integer(),
    n = integer(),
    mean = numeric(),
    se = numeric(),
    stringsAsFactors = FALSE
  )
}

#' Standard menstrual cycle phases
#'
#' Returns the conventional textbook day ranges and ovulation day used as
#' a frame for reading [cycle_summary()] output.
#'
#' @return A list with elements `phases` (data frame with `phase`, `xmin`,
#'   `xmax`) and `ovulation_day` (integer).
#'
#' @examples
#' cycle_phases()
#'
#' @export
cycle_phases <- function() {
  list(
    phases = data.frame(
      phase = factor(
        c("Menstrual", "Follicular", "Ovulatory", "Luteal"),
        levels = c("Menstrual", "Follicular", "Ovulatory", "Luteal")
      ),
      xmin = c(0.5, 5.5, 13.5, 16.5),
      xmax = c(5.5, 13.5, 16.5, 35.5)
    ),
    ovulation_day = 14L
  )
}
