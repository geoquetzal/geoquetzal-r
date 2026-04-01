\name{lugares_poblados}
\alias{lugares_poblados}
\title{Load pre-aggregated lugar poblado indicators from INE Censo 2018}
\usage{
lugares_poblados(departamento = NULL, municipio = NULL)
}
\arguments{
\item{departamento}{Character name or integer code. Filters after
  downloading the full file.}
\item{municipio}{Character name or integer code.}
\item{lugar_poblado}{Integer. 6-digit lugar poblado code (e.g. \code{301001}).
  Returns a single-row data.frame when matched.}
}
\value{
A data.frame with one row per lugar poblado. Use
\code{names(lugares_poblados())} to see all 200+ column names.
}
\description{
Returns one row per lugar poblado (sub-municipal locality) with
pre-computed counts and averages for demographics, ethnicity, language,
education, disability, employment, housing, and services.
Downloads a single Parquet file from GitHub Releases and caches it.

There are 20,254 lugares poblados across Guatemala — the first
sub-municipal census dataset available for Guatemala.

Columns are raw counts, not percentages. Columns ending in \code{_nulo}
contain non-response counts for response rate estimation.
}
\note{
Lugares poblados with codes ending in \code{999} (e.g. \code{102999})
represent unnamed informal settlements ("Otros Lugares Poblados") with
\code{NULL} coordinates. They are included in the data but cannot be mapped.
}
\examples{
\donttest{
df <- lugares_poblados()
df <- lugares_poblados(departamento = "Sacatepequez")
df <- lugares_poblados(municipio = "Antigua Guatemala")
df <- lugares_poblados(lugar_poblado = 301001L)

# Compute internet access rate
df <- lugares_poblados(municipio = "Antigua Guatemala")
df <- lugares_poblados(lugar_poblado = 301001L)
df$pct_internet <- df$pch9_i_si / (df$pch9_i_si + df$pch9_i_no) * 100
}
}
\seealso{
\code{\link{voronoi_lugares_poblados}()} for polygon geometry,
\code{\link{describe_lugares_poblados}()} for column descriptions.
}
