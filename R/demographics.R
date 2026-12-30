library(readxl)
library(BSol.mapR)
library(writexl)
library(ggplot2)
source("R/functions.R")

park_coords <- read_excel(
  "data/park_multi_access_info_2024.xlsx",
  "Park Locations"
)

park = "Small Heath Park"

# Using 1km reference distance
distance = 1.2

############################################################################
#                   Estimate park local demographics                       #
############################################################################

park_info <- get_park_info(
  park_coords,
  park_name = park,
  distance*1000)

print(park_info)