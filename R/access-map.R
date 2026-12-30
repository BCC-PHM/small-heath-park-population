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
#                  Estimate percentage LSOA coverage                       #
############################################################################

# Get all postcodes in each LSOA within 10 minutes walking distance
LSOA_coverage <- get_LSOA_coverage(
  park_coords,
  park,
  dist_m = distance*1000
)

# Plot postcode coverage percentage
map <- plot_map(
  LSOA_coverage,
  value_header = "overlap_perc",
  map_type = "LSOA21",
  area_name = "Birmingham",
  map_title = "Percentage of Population within 15 minute walk of Small Heath Park",
  #fill_title = "",
  fill_missing = 0,
  textNA = NA,
  style = "cont"
)
map
save_map(map,"output/small-health-park-access-map.png")