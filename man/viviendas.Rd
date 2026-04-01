\name{viviendas}
\alias{viviendas}
\alias{vivienda}
\title{Load housing unit microdata from INE Censo 2018}
\usage{
viviendas(departamento = NULL, municipio = NULL)

vivienda(departamento = NULL, municipio = NULL)
}
\arguments{
\item{departamento}{Character name or integer code.}
\item{municipio}{Character name or integer code.}
}
\value{
A data.frame with one row per housing unit (~3,300,000 total).
}
\description{
Each row is one housing unit. Downloads Parquet files from GitHub.
\code{vivienda()} is a backward-compatible alias for \code{viviendas()}.

Key variables: housing type (\code{PCV1}), wall material (\code{PCV2}),
roof material (\code{PCV3}), condition (\code{PCV4}), floor material (\code{PCV5}).
}
\examples{
\donttest{
viviendas(departamento = "Huehuetenango")
viviendas(municipio = "Antigua Guatemala")
}
}
\seealso{
\code{\link{describe_viviendas}()} for variable descriptions.
}
