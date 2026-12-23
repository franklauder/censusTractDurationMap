library(shiny)
library(bslib)
library(sf)
library(dplyr)
library(leaflet)
library(htmltools)
library(renv)



map_dur_sf <- readRDS("data/map_dur_app.rds")

map_dur_sf |> glimpse()


state_bbox <- as.numeric(st_bbox(map_dur_sf))
max_val <- max(abs(log(map_dur_sf$duration_mult)), na.rm = TRUE)
rr_min <- floor(min(map_dur_sf$duration_mult, na.rm = TRUE) * 10) / 10
rr_max <- ceiling(max(map_dur_sf$duration_mult, na.rm = TRUE) * 10) /10

pal_car <- colorNumeric(
  palette = "RdYlBu",
  domain = c(-max_val, max_val),
  reverse = TRUE
)

make_labels <- function(df) {
  sprintf(
    "<strong>Tract GEOID:</strong> %s<br/> 
     <strong>Duration Rate Multiplier:</strong> %.2fx<br/>
     <strong>95%% CrI:</strong> [%.2fx, %.2fx]",
    df$GEOID,
    df$duration_mult,
    df$duration_mult_lower,
    df$duration_mult_upper
  ) |> lapply(HTML)
}