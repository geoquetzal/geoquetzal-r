\name{voronoi_lugares_poblados}
\alias{voronoi_lugares_poblados}
\title{Generate Voronoi polygon approximations for lugar poblado boundaries}
\usage{
voronoi_lugares_poblados(departamento = NULL, municipio = NULL)
}
\arguments{
\item{departamento}{Character name or integer code.}
\item{municipio}{Character name or integer code.}
}
\value{
An \code{sf} object with one row per lugar poblado (valid coordinates only).
Columns: \code{departamento}, \code{municipio}, \code{lugar_poblado},
\code{nombre}, \code{lat}, \code{longitud}, and polygon geometry (EPSG:4326).
}
\description{
Since INE Guatemala does not publish official lugar poblado boundaries,
this function generates Voronoi tessellations from lugar poblado centroids
clipped to municipio boundaries. The polygons are approximations suitable
for choropleth visualization.
}
\note{
Lugares poblados with \code{NULL} coordinates (codes ending in \code{999}) are
excluded. Municipios with only one lugar poblado return the full municipio
polygon. These polygons are approximations — do not use for area
calculations or official cartography.
}
\examples{
\donttest{
library(geoquetzal)
library(ggplot2)

vor <- voronoi_lugares_poblados(municipio = "Antigua Guatemala")
lp  <- lugares_poblados(municipio = "Antigua Guatemala")
lp  <- lp[, !names(lp) \%in\% c("nombre", "lat", "longitud", "area")]
gdf <- merge(vor, lp, by = c("departamento", "municipio", "lugar_poblado"))
gdf$pct_internet <- gdf$pch9_i_si / (gdf$pch9_i_si + gdf$pch9_i_no) * 100

ggplot(gdf) +
  geom_sf(aes(fill = pct_internet), color = "white", linewidth = 0.3) +
  scale_fill_viridis_c(name = "\% Internet") +
  theme_minimal() +
  labs(title = "Acceso a internet por lugar poblado")
}
}
\seealso{
\code{\link{lugares_poblados}()} for pre-aggregated census indicators.
}
