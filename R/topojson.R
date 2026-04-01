# ---- TopoJSON reader ----
# Manually decodes quantized TopoJSON using only jsonlite + sf.
# Same logic as the Python version in cache.py.

#' @keywords internal
.read_topojson <- function(path) {
  topo <- jsonlite::fromJSON(path, simplifyVector = FALSE)

  arcs_raw <- topo$arcs
  transform <- topo$transform

  # Dequantize arcs
  if (!is.null(transform)) {
    sx <- transform$scale[[1]]
    sy <- transform$scale[[2]]
    tx <- transform$translate[[1]]
    ty <- transform$translate[[2]]

    decoded_arcs <- lapply(arcs_raw, function(arc) {
      x <- 0
      y <- 0
      coords <- matrix(nrow = length(arc), ncol = 2)
      for (i in seq_along(arc)) {
        x <- x + arc[[i]][[1]]
        y <- y + arc[[i]][[2]]
        coords[i, ] <- c(x * sx + tx, y * sy + ty)
      }
      coords
    })
  } else {
    decoded_arcs <- lapply(arcs_raw, function(arc) {
      do.call(rbind, lapply(arc, function(pt) c(pt[[1]], pt[[2]])))
    })
  }

  # Resolve arc index (negative = reversed)
  resolve_arc <- function(idx) {
    if (idx >= 0) {
      decoded_arcs[[idx + 1]]  # R is 1-indexed
    } else {
      arc <- decoded_arcs[[abs(idx)]]  # ~idx in Python = abs(idx) in R for 0-indexed
      arc[nrow(arc):1, , drop = FALSE]
    }
  }

  # Build a coordinate ring from arc indices
  build_ring <- function(arc_indices) {
    coords <- NULL
    for (idx in arc_indices) {
      arc_coords <- resolve_arc(idx)
      if (!is.null(coords)) {
        arc_coords <- arc_coords[-1, , drop = FALSE]  # skip first (shared with previous)
      }
      coords <- rbind(coords, arc_coords)
    }
    coords
  }

  # Convert TopoJSON geometry to sf geometry
  topo_to_sfg <- function(geom) {
    gtype <- geom$type

    if (gtype == "Polygon") {
      rings <- lapply(geom$arcs, function(ring_indices) {
        build_ring(unlist(ring_indices))
      })
      sf::st_polygon(rings)
    } else if (gtype == "MultiPolygon") {
      polys <- lapply(geom$arcs, function(polygon) {
        rings <- lapply(polygon, function(ring_indices) {
          build_ring(unlist(ring_indices))
        })
        rings
      })
      sf::st_multipolygon(polys)
    } else if (gtype == "LineString") {
      coords <- build_ring(unlist(geom$arcs))
      sf::st_linestring(coords)
    } else if (gtype == "Point") {
      pt <- unlist(geom$coordinates)
      if (!is.null(transform)) {
        pt <- c(pt[1] * sx + tx, pt[2] * sy + ty)
      }
      sf::st_point(pt)
    } else {
      sf::st_point(c(NA_real_, NA_real_))  # fallback
    }
  }

  # Build GeoDataFrame
  obj_name <- names(topo$objects)[[1]]
  geometries <- topo$objects[[obj_name]]$geometries

  # Extract properties and geometries
  props_list <- lapply(geometries, function(g) {
    p <- g$properties
    if (!is.null(g$id) && is.null(p$id)) {
      p$id <- g$id
    }
    as.data.frame(p, stringsAsFactors = FALSE)
  })

  geoms <- lapply(geometries, topo_to_sfg)

  props_df <- do.call(rbind, props_list)
  sfc <- sf::st_sfc(geoms, crs = 4326)
  sf::st_sf(props_df, geometry = sfc)
}
