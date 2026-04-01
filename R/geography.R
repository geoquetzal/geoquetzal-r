# ---- Internal cleaning functions ----

#' @keywords internal
.clean_minfin_deptos <- function(gdf) {
  # Rename columns
  if ("id" %in% names(gdf)) names(gdf)[names(gdf) == "id"] <- "codigo_depto"
  if ("Departamento" %in% names(gdf)) names(gdf)[names(gdf) == "Departamento"] <- "departamento"

  gdf$codigo_depto <- as.integer(gdf$codigo_depto)

  # MINFIN uses codes x100 (100=Guatemala, 700=Solola)
  if (max(gdf$codigo_depto, na.rm = TRUE) > 22) {
    gdf$codigo_depto <- gdf$codigo_depto %/% 100L
  }

  # Drop non-departamento features (Belice)
  gdf <- gdf[gdf$codigo_depto %in% 1:22, ]

  # Replace with canonical INE names
  idx <- match(gdf$codigo_depto, as.integer(names(.departamento_codes)))
  gdf$departamento <- ifelse(!is.na(idx), .departamento_codes[idx], gdf$departamento)

  # Add area
  projected <- sf::st_transform(gdf, 32616)
  gdf$area_km2 <- round(as.numeric(sf::st_area(projected)) / 1e6, 2)

  gdf
}

#' @keywords internal
.clean_minfin_munis <- function(gdf) {
  # Rename columns
  if ("id" %in% names(gdf)) names(gdf)[names(gdf) == "id"] <- "codigo_muni"
  if ("Municipio" %in% names(gdf)) names(gdf)[names(gdf) == "Municipio"] <- "municipio"
  if ("id_depto" %in% names(gdf)) names(gdf)[names(gdf) == "id_depto"] <- "codigo_depto"
  if ("Departamento" %in% names(gdf)) names(gdf)[names(gdf) == "Departamento"] <- "departamento"

  gdf$codigo_muni <- as.integer(gdf$codigo_muni)
  gdf$codigo_depto <- as.integer(gdf$codigo_depto)

  # MINFIN uses depto codes x100
  if (max(gdf$codigo_depto, na.rm = TRUE) > 22) {
    gdf$codigo_depto <- gdf$codigo_depto %/% 100L
  }

  # Separate municipios, lakes, and other
  cat_df <- .get_catalogo()
  valid_codes <- cat_df$codigo_muni

  munis <- gdf[gdf$codigo_muni %in% valid_codes, ]
  non_munis <- gdf[!gdf$codigo_muni %in% valid_codes, ]
  lagos <- non_munis[grepl("Lago", non_munis$municipio, ignore.case = TRUE), ]

  # Replace with canonical INE names
  idx <- match(munis$codigo_depto, as.integer(names(.departamento_codes)))
  munis$departamento <- ifelse(!is.na(idx), .departamento_codes[idx], munis$departamento)

  muni_lookup <- stats::setNames(cat_df$municipio, cat_df$codigo_muni)
  idx <- match(munis$codigo_muni, as.integer(names(muni_lookup)))
  munis$municipio <- ifelse(!is.na(idx), muni_lookup[idx], munis$municipio)

  # Add area
  projected <- sf::st_transform(munis, 32616)
  munis$area_km2 <- round(as.numeric(sf::st_area(projected)) / 1e6, 2)

  # Clean lakes
  if (nrow(lagos) > 0) {
    proj_lagos <- sf::st_transform(lagos, 32616)
    lagos$area_km2 <- round(as.numeric(sf::st_area(proj_lagos)) / 1e6, 2)
    lagos$nombre <- lagos$municipio
    lagos <- lagos[, c("nombre", "geometry", "area_km2")]
  }

  list(munis = munis, lagos = lagos)
}


# ---- Public API ----

#' Load departamento boundaries for Guatemala
#'
#' Returns an `sf` object with 22 departamento polygons. Boundaries are
#' bundled in the package from MINFIN (Ministerio de Finanzas Publicas)
#' with INE codes built in. Loads instantly, no internet needed.
#'
#' @param name Character name or integer code to filter. Accent-insensitive.
#'   Can be a vector for multiple departamentos.
#' @param region Character region name (e.g. `"V - Central"`).
#' @return An `sf` object with one row per departamento.
#' @examples
#' departamentos()
#' departamentos("Sacatepequez")
#' departamentos(3)
#' departamentos(region = "V - Central")
#' @export
departamentos <- function(name = NULL, region = NULL) {
  path <- system.file("extdata", "deptos.json", package = "geoquetzal")
  gdf <- .read_topojson(path)
  gdf <- .clean_minfin_deptos(gdf)

  if (!is.null(region)) {
    norm_region <- .normalize_name(region)
    matched <- NULL
    for (key in names(.regiones)) {
      if (grepl(norm_region, .normalize_name(key), fixed = TRUE)) {
        matched <- .regiones[[key]]
        break
      }
    }
    if (is.null(matched)) {
      stop(sprintf(
        "Regi\u00f3n '%s' no encontrada. Regiones v\u00e1lidas:\n%s",
        region, paste(" ", names(.regiones), collapse = "\n")
      ))
    }
    codes <- sapply(matched, function(d) .resolve_departamento(d)$code)
    gdf <- gdf[gdf$codigo_depto %in% codes, ]
  }

  if (!is.null(name)) {
    if (!is.list(name)) name <- as.list(name)
    codes <- sapply(name, function(n) .resolve_departamento(n)$code)
    gdf <- gdf[gdf$codigo_depto %in% codes, ]
  }

  gdf
}


#' Load municipio boundaries for Guatemala
#'
#' Returns an `sf` object with 340 municipio polygons. Boundaries are
#' bundled from MINFIN with INE codes. For Guatemala City zone-level
#' polygons, use `zonas = TRUE` (downloads from GADM).
#'
#' @param departamento Character name or integer code to filter by
#'   parent departamento. Can be a vector.
#' @param name Character name or integer code for a specific municipio.
#' @param zonas Logical. If `TRUE`, return Guatemala City zone polygons
#'   from GADM v4.1. Default `FALSE`.
#' @return An `sf` object with one row per municipio.
#' @examples
#' municipios("Sacatepequez")
#' municipios(departamento = 3)
#' municipios(name = "Antigua Guatemala")
#' municipios(name = 301)
#' @export
municipios <- function(departamento = NULL, name = NULL, zonas = FALSE) {
  if (zonas) {
    stop(
      "zonas = TRUE requiere GADM. ",
      "Esta funcionalidad estar\u00e1 disponible en una futura versi\u00f3n del paquete R. ",
      "Use la versi\u00f3n Python: gq.municipios('Guatemala', zonas=True)",
      call. = FALSE
    )
  }

  path <- system.file("extdata", "munis.json", package = "geoquetzal")
  gdf_raw <- .read_topojson(path)
  result <- .clean_minfin_munis(gdf_raw)
  gdf <- result$munis

  if (!is.null(departamento)) {
    if (!is.list(departamento)) departamento <- as.list(departamento)
    codes <- sapply(departamento, function(d) .resolve_departamento(d)$code)
    gdf <- gdf[gdf$codigo_depto %in% codes, ]
  }

  if (!is.null(name)) {
    resolved <- .resolve_municipio(name)
    gdf <- gdf[gdf$codigo_muni == resolved$code, ]
  }

  gdf
}


#' Load lake boundaries for Guatemala
#'
#' Returns polygons for Lago de Atitlan and Lago de Amatitlan,
#' extracted from bundled MINFIN boundary data.
#'
#' @return An `sf` object with one row per lake (nombre, geometry, area_km2).
#' @examples
#' lagos()
#' @export
lagos <- function() {
  path <- system.file("extdata", "munis.json", package = "geoquetzal")
  gdf_raw <- .read_topojson(path)
  result <- .clean_minfin_munis(gdf_raw)
  result$lagos
}


#' Download the national boundary of Guatemala
#'
#' Downloads the country outline from GADM v4.1. Cached after first download.
#'
#' @return An `sf` object with one row (the country polygon).
#' @examples
#' \donttest{
#' country()
#' }
#' @export
country <- function() {
  url <- "https://geodata.ucdavis.edu/gadm/gadm4.1/json/gadm41_GTM_0.json"
  cached <- .download_cached(url, "gadm41_GTM_0.json")
  gdf <- sf::st_read(cached, quiet = TRUE)
  names(gdf)[names(gdf) == "COUNTRY"] <- "pais"
  projected <- sf::st_transform(gdf, 32616)
  gdf$area_km2 <- round(as.numeric(sf::st_area(projected)) / 1e6, 2)
  gdf
}
