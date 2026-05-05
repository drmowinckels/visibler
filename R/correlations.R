#' Correlation matrix of trackers
#'
#' Computes the pairwise correlation matrix across columns of a tracker
#' matrix using pairwise complete observations. Optionally re-orders the
#' matrix so that similarly-behaving trackers sit near each other (using
#' `1 - |r|` as a distance and average-linkage hierarchical clustering).
#'
#' @param mat Numeric matrix from [visible_matrix()].
#' @param reorder Whether to re-order rows and columns by clustering.
#' @param method Correlation method (`"pearson"`, `"spearman"`, or
#'   `"kendall"`). Defaults to `"pearson"`.
#'
#' @return A numeric matrix of correlations with the same dimnames as
#'   `mat`, possibly reordered. The diagonal is set to `NA` so the caller
#'   can locate strongest off-diagonal pairs with `which.max()` /
#'   `which.min()`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 3L) tracker_correlations(m)[1:3, 1:3]
#'
#' @export
tracker_correlations <- function(mat, reorder = TRUE, method = "pearson") {
  if (!is.matrix(mat) || ncol(mat) < 2L) {
    stop("`mat` must be a matrix with at least two columns.", call. = FALSE)
  }
  mat <- drop_uncorrelatable(mat, method = method)
  if (ncol(mat) < 2L) {
    stop(
      "Fewer than two columns share enough overlap to correlate.",
      call. = FALSE
    )
  }
  cm <- suppressWarnings(
    stats::cor(mat, use = "pairwise.complete.obs", method = method)
  )
  remaining_na <- is.na(cm) & row(cm) != col(cm)
  if (any(remaining_na)) {
    warning(
      sprintf(
        "%d tracker pair(s) lacked overlap; treating as r = 0 for clustering.",
        sum(remaining_na) %/% 2L
      ),
      call. = FALSE
    )
    cm[remaining_na] <- 0
  }
  if (isTRUE(reorder) && ncol(cm) >= 3L) {
    d <- stats::as.dist(1 - abs(cm))
    ord <- stats::hclust(d, method = "average")$order
    cm <- cm[ord, ord, drop = FALSE]
  }
  diag(cm) <- NA_real_
  cm
}

drop_uncorrelatable <- function(mat, method = "pearson") {
  cm <- suppressWarnings(
    stats::cor(mat, use = "pairwise.complete.obs", method = method)
  )
  off_diag_all_na <- vapply(
    seq_len(ncol(cm)),
    function(i) all(is.na(cm[i, -i])),
    logical(1L)
  )
  if (any(off_diag_all_na)) {
    warning(
      sprintf(
        "Dropped %d tracker(s) with no overlap to others: %s.",
        sum(off_diag_all_na),
        paste(sQuote(colnames(mat)[off_diag_all_na]), collapse = ", ")
      ),
      call. = FALSE
    )
    mat <- mat[, !off_diag_all_na, drop = FALSE]
  }
  mat
}

#' Hierarchical clustering of trackers
#'
#' Wraps [stats::hclust()] over `1 - |r|` to give a tree of trackers that
#' move similarly. Returns the bare hclust object so the caller can render
#' it with their dendrogram tool of choice.
#'
#' @inheritParams tracker_correlations
#' @param hclust_method Linkage method passed to [stats::hclust()].
#'   Defaults to `"ward.D2"`.
#'
#' @return An `hclust` object.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' m <- visible_matrix(v)
#' if (ncol(m) >= 3L) cluster_trackers(m)
#'
#' @export
cluster_trackers <- function(
  mat,
  method = "pearson",
  hclust_method = "ward.D2"
) {
  if (!is.matrix(mat) || ncol(mat) < 3L) {
    stop("`mat` must be a matrix with at least three columns.", call. = FALSE)
  }
  mat <- drop_uncorrelatable(mat, method = method)
  if (ncol(mat) < 3L) {
    stop(
      "Fewer than three columns share enough overlap to cluster.",
      call. = FALSE
    )
  }
  cm <- suppressWarnings(
    stats::cor(mat, use = "pairwise.complete.obs", method = method)
  )
  cm[is.na(cm)] <- 0
  d <- stats::as.dist(1 - abs(cm))
  stats::hclust(d, method = hclust_method)
}
