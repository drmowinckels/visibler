#' Find the longest contiguous run of `TRUE`
#'
#' @param flag Logical vector. `NA` is treated as `FALSE`.
#' @param dates Date vector aligned with `flag`.
#' @param values Optional numeric vector aligned with `flag`. When supplied,
#'   the mean of `values` over the longest run is returned in `$mean`.
#'
#' @return `NULL` if no `TRUE` runs are present, otherwise a list with
#'   elements `start`, `end`, `length`, and (if `values` was supplied)
#'   `mean`.
#'
#' @examples
#' dates <- as.Date("2024-01-01") + 0:9
#' flag  <- c(FALSE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE, FALSE, TRUE, FALSE)
#' longest_run(flag, dates)
#'
#' @export
longest_run <- function(flag, dates, values = NULL) {
  flag[is.na(flag)] <- FALSE
  if (!any(flag)) {
    return(NULL)
  }
  r <- rle(flag)
  lens <- r$lengths
  lens[!r$values] <- 0L
  idx <- which.max(lens)
  if (lens[idx] == 0L) {
    return(NULL)
  }
  end_pos <- sum(r$lengths[seq_len(idx)])
  start_pos <- end_pos - r$lengths[idx] + 1L
  out <- list(
    start = dates[start_pos],
    end = dates[end_pos],
    length = r$lengths[idx]
  )
  if (!is.null(values)) {
    out$mean <- mean(values[start_pos:end_pos], na.rm = TRUE)
  }
  out
}

#' Episodes from a logical flag
#'
#' @param flag Logical vector. `NA` is treated as `FALSE`.
#' @param dates Date vector aligned with `flag`.
#'
#' @return `NULL` if no `TRUE` runs are present, otherwise a data frame with
#'   one row per episode and columns `start`, `end`, `length`.
#'
#' @examples
#' dates <- as.Date("2024-01-01") + 0:6
#' rle_episodes(c(TRUE, TRUE, FALSE, TRUE, FALSE, TRUE, TRUE), dates)
#'
#' @export
rle_episodes <- function(flag, dates) {
  flag[is.na(flag)] <- FALSE
  if (!any(flag)) {
    return(NULL)
  }
  r <- rle(flag)
  ends <- cumsum(r$lengths)
  starts <- c(1L, ends[-length(ends)] + 1L)
  data.frame(
    start = dates[starts[r$values]],
    end = dates[ends[r$values]],
    length = r$lengths[r$values]
  )
}
