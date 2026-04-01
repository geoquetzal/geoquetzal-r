# =====================================================================
#  Voronoi polygon approximations for lugar poblado boundaries
# =====================================================================

#' Generate Voronoi polygon approximations for lugar poblado boundaries
#'
#' Since INE Guatemala does not publish official lugar poblado boundaries,
#' this function generates Voronoi tessellations from lugar poblado
#' centroids clipped to municipio boundaries. The polygons are
#' approximations suitable for choropleth visualization.
#'
#' @param departamento Character name or integer code.
#' @param municipio Character name or integer code.
#' @return An `sf` object with one row per lugar poblado (with valid
#'   coordinates), containing columns: `departamento`, `municipio`,
#'   `lugar_poblado`, `nombre`, `lat`, `longitud`, and polygon geometry
#'   in EPSG:4326.
#'
#' @note
#' - Lugares poblados with `NULL` coordinates (codes ending in `999`,
#'   e.g. `102999`) are excluded — they represent unnamed informal
#'   settlements without a defined centroid.
#' - Municipios with only one lugar poblado return the full municipio
#'   boundary as the Voronoi cell.
#' - These polygons are approximations for visualization only. Do not
#'   use for area calculations or official cartography.
#'
#' @examples
#' \donttest{
#' library(geoquetzal)
#' library(ggplot2)
#'
#' # Voronoi polygons for a single municipio
#' vor <- voronoi_lugares_poblados(municipio = "Antigua Guatemala")
#'
#' # Join with census data for a choropleth
#' lp  <- lugares_poblados(municipio = "Antigua Guatemala")
#' lp  <- lp[, !names(lp) %in% c("nombre", "lat", "longitud", "area")]
#' gdf <- merge(vor, lp, by = c("departamento", "municipio", "lugar_poblado"))
#' gdf$pct_internet <- gdf$pch9_i_si / (gdf$pch9_i_si + gdf$pch9_i_no) * 100
#'
#' ggplot(gdf) +
#'   geom_sf(aes(fill = pct_internet), color = "white", linewidth = 0.3) +
#'   scale_fill_viridis_c(name = "% Internet") +
#'   theme_minimal() +
#'   labs(title = "Acceso a internet por lugar poblado",
#'        subtitle = "Antigua Guatemala, Censo 2018")
#' }
#' @seealso [lugares_poblados()] for pre-aggregated census indicators.
#' @export
voronoi_lugares_poblados <- function(departamento = NULL, municipio = NULL) {

  # Disable s2 spherical geometry for this function — Voronoi tessellation
  # works in projected UTM coordinates and degenerate vertices (duplicate
  # centroids) can cause s2 to error on intersection. Restore on exit.
  s2_was_on <- sf::sf_use_s2()
  if (s2_was_on) sf::sf_use_s2(FALSE)
  on.exit(if (s2_was_on) sf::sf_use_s2(TRUE), add = TRUE)

  # Load lugares poblados
  lp <- lugares_poblados(departamento = departamento, municipio = municipio)
  lp_valid <- lp[!is.na(lp$longitud) & !is.na(lp$lat), ]

  n_excluded <- nrow(lp) - nrow(lp_valid)
  if (n_excluded > 0) {
    message(sprintf(
      "   \u2139 %d lugares poblados excluidos por coordenadas nulas (c\u00f3digos terminados en 999).",
      n_excluded
    ))
  }
  if (nrow(lp_valid) == 0) {
    stop("No se encontraron lugares poblados con coordenadas v\u00e1lidas.", call. = FALSE)
  }

  # Load municipio boundaries
  if (!is.null(municipio)) {
    resolved <- .resolve_municipio(municipio)
    munis <- municipios(departamento = resolved$depto_code)
  } else if (!is.null(departamento)) {
    munis <- municipios(departamento = departamento)
  } else {
    munis <- municipios()
  }

  # Convert to sf points (keep coordinate columns for output)
  lp_sf <- sf::st_as_sf(
    lp_valid,
    coords = c("longitud", "lat"),
    crs = 4326,
    remove = FALSE
  )

  keep_cols <- c("departamento", "municipio", "lugar_poblado", "nombre", "lat", "longitud")

  # Process each municipio
  out_list <- list()

  for (muni_code in unique(lp_valid$municipio)) {

    pts_m  <- lp_sf[lp_sf$municipio == muni_code, ]
    muni_m <- munis[munis$codigo_muni == muni_code, ]
    if (nrow(muni_m) == 0 || nrow(pts_m) == 0) next

    muni_geom <- suppressMessages(suppressWarnings(sf::st_union(sf::st_geometry(muni_m))))

    if (nrow(pts_m) == 1) {
      # Single place: return the full municipio polygon
      row_df <- as.data.frame(pts_m)[1, keep_cols, drop = FALSE]
      out_list[[length(out_list) + 1]] <- sf::st_sf(
        row_df,
        geometry = sf::st_transform(muni_geom, 4326)
      )
      next
    }

    # Project to UTM 16N for accurate Voronoi tessellation
    pts_m_proj   <- sf::st_transform(pts_m, 32616)
    muni_proj    <- sf::st_transform(muni_geom, 32616)

    # Expanded bounding box for bounded Voronoi regions
    env <- sf::st_as_sfc(
      sf::st_bbox(sf::st_buffer(muni_proj, dist = 5000))
    )

    # Generate Voronoi from multipoint (projected)
    vor_col   <- sf::st_voronoi(suppressMessages(suppressWarnings(sf::st_union(pts_m_proj))), envelope = env)
    vor_polys <- sf::st_cast(
      sf::st_collection_extract(vor_col, "POLYGON"),
      "POLYGON"
    )
    # Make valid before clipping — GEOS can produce near-degenerate edges
    vor_sf <- sf::st_sf(
      geometry = sf::st_make_valid(vor_polys),
      crs = 32616
    )
    muni_proj_valid <- sf::st_make_valid(muni_proj)

    # Clip to municipio boundary (projected); skip municipio on topology error
    vor_clip <- tryCatch(
      suppressMessages(suppressWarnings(sf::st_intersection(vor_sf, muni_proj_valid))),
      error = function(e) {
        message(sprintf(
          "   ⚠ Municipio %d: error de topología, omitido (%s)",
          muni_code, conditionMessage(e)
        ))
        NULL
      }
    )
    if (is.null(vor_clip) || nrow(vor_clip) == 0) next

    # Match each clipped polygon to its source point via nearest centroid
    vor_cents    <- suppressMessages(suppressWarnings(sf::st_centroid(sf::st_geometry(vor_clip))))
    vor_cents_sf <- sf::st_sf(geometry = vor_cents, crs = 32616)
    nearest_idx  <- sf::st_nearest_feature(vor_cents_sf, pts_m_proj)

    attrs <- as.data.frame(pts_m)[nearest_idx, keep_cols, drop = FALSE]
    row.names(attrs) <- NULL

    out_list[[length(out_list) + 1]] <- sf::st_sf(
      attrs,
      geometry = sf::st_transform(sf::st_geometry(vor_clip), 4326)
    )
  }

  if (length(out_list) == 0) {
    stop("No se pudieron generar pol\u00edgonos Voronoi.", call. = FALSE)
  }

  result <- do.call(rbind, out_list)
  row.names(result) <- NULL
  message(sprintf("   \u2713 %d pol\u00edgonos Voronoi generados", nrow(result)))
  result
}
