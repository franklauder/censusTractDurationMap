library(shiny)
library(bslib)
library(sf)
library(dplyr)
library(leaflet)
library(htmltools)
library(renv)



map_dur_sf <- readRDS("data/map_dur_app.rds")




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

ui <- page_sidebar(
  title = "Massacusetts Census Tract Acccident Duration",
  theme = bs_theme(bootswatch = "flatly"),
  fillable = TRUE,
  
  sidebar = sidebar(
    width = 300,
    sliderInput(
      inputId = "rr_range",
      label = "Filter Duration Multiplier (RR):",
      min = rr_min,
      max = rr_max,
      value = c(rr_min, rr_max),
      step = 0.1,
      post = "x"
    ),
    selectizeInput(
      inputId = "selected_geoid",
      label = "Zoom to Census Tract (GEOID):",
      choices = c("All Tracts" = "", sort(unique(map_dur_sf$GEOID))),
      selected = "",
      options = list(placeholder = "Type or select a GEOID...")
    ),
    actionButton(
      inputId = "reset_view",
      label = "Reset Map & Filters",
      class = "btn-outline-secondary w-100 mt-2"
    ),
    hr(),
    uiOutput("tract_summary"),
    helpText(
      "Legend Values greater than 1.0x (red) indicate longer accident duration then the statewide baseline ",
      "after adjusting for road type, hour of day,  weekday/weekend, month"
      
    )
  ),
  card(
    full_screen = TRUE,
    card_body(
      padding = 0,
      leafletOutput("duration_map", height = "100%")
    )
  )
)

