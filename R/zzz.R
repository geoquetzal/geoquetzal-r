# Package environment for caching loaded data
.gq_env <- new.env(parent = emptyenv())

#' @importFrom sf st_sf st_sfc st_polygon st_multipolygon st_linestring
#'   st_point st_transform st_area st_read
#' @importFrom jsonlite fromJSON
#' @importFrom curl curl_download
#' @importFrom stringi stri_trans_general
#' @importFrom tools R_user_dir
#' @importFrom utils read.csv capture.output
#' @importFrom stats setNames
#' @keywords internal
.onLoad <- function(libname, pkgname) {
  .gq_env$cache_dir <- NULL
  .gq_env$catalogo <- NULL
}
