#' Read a Visible app CSV export
#'
#' Reads the CSV exported from the Visible app (Settings -> Export Data).
#' Either a file path or the raw text of the file may be supplied.
#'
#' @param path Path to the `visible.csv` file. Mutually exclusive with `text`.
#' @param text A character scalar with the full contents of the CSV. Useful
#'   when the file has already been read into memory (e.g. in a WebR session
#'   from a browser file picker).
#'
#' @return A data frame with the trimmed column names from the export. The
#'   four columns required downstream are `observation_date`, `tracker_name`,
#'   `tracker_category` and `observation_value`.
#'
#' @examples
#' csv_text <- paste(
#'   "observation_date,tracker_name,tracker_category,observation_value",
#'   "2024-01-01,Stability Score,Measurement,3",
#'   "2024-01-01,HRV,Measurement,55",
#'   "2024-01-02,Stability Score,Measurement,4",
#'   sep = "\n"
#' )
#' read_visible(text = csv_text)
#'
#' @export
read_visible <- function(path = NULL, text = NULL) {
  if (is.null(path) && is.null(text)) {
    cli::cli_abort("Supply either {.arg path} or {.arg text}.")
  }
  if (!is.null(path) && !is.null(text)) {
    cli::cli_abort("Supply only one of {.arg path} or {.arg text}.")
  }
  if (!is.null(path)) {
    if (!file.exists(path)) {
      cli::cli_abort("File not found: {.path {path}}.")
    }
    raw <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  } else {
    if (!is.character(text) || length(text) != 1L) {
      cli::cli_abort("{.arg text} must be a length-one character vector.")
    }
    raw <- utils::read.csv(
      text = text,
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
  }
  names(raw) <- trimws(names(raw))
  required <- c(
    "observation_date",
    "tracker_name",
    "tracker_category",
    "observation_value"
  )
  missing <- setdiff(required, names(raw))
  if (length(missing) > 0L) {
    cli::cli_abort(c(
      "Uploaded file is missing column(s): {.field {missing}}.",
      i = "Make sure you exported from Settings -> Export Data."
    ))
  }
  raw
}
