library(readxl)
library(BSol.mapR)
library(writexl)
library(ggplot2)
library(bcctheme)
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

############################################################################
#                             Plot Ethnicity                               #
############################################################################

# Calculate Birmingham ethnicity percentages
brum_ethnicity <- wm_eths %>%
  filter(
    In_Birmingham,
    Ethnic_Group != "Total_Population"
    ) %>%
  group_by(Ethnic_Group) %>%
  summarise(
    Value = sum(Observation),
    .groups = "drop"
    ) %>%
  mutate(
    percentage = Value / sum(Value),
    group = "Birmingham"
  )

# Calculate Small Heath Park ethnicity percentages
ethnicity <- park_info %>% 
  slice(5:24) %>%
  rename(Ethnic_Group = Metric) %>%
  filter(
    Ethnic_Group != "Total_Population"
  ) %>%
  mutate(
    Value = as.numeric(Value),
    percentage = Value / sum(Value),
    group = "Small Heath Park"
  ) %>%
  # Join Birmingham values
  rbind(
    brum_ethnicity
  ) %>%
  # reduce ethnicity names
  mutate(
    Broad_Group = stringr::str_remove(Ethnic_Group, ":\\s.*"),
    Ethnic_Group = stringr::str_remove(Ethnic_Group, ".*:\\s"),
    Ethnic_Group = case_when(
      grepl("English", Ethnic_Group) ~ "White British",
      grepl("Mixed", Ethnic_Group) ~ "Other Mixed/Multiple",
      TRUE ~ Ethnic_Group
    )
  ) %>%
  arrange(
    desc(Broad_Group), desc(Ethnic_Group)
  ) %>%
  mutate(
    Ethnic_Group = factor(
      Ethnic_Group,
      levels = unique(Ethnic_Group)
    )
  )
  
eth_plt <- ggplot(ethnicity, aes(y = Ethnic_Group, x = percentage, fill = group)) +
  geom_col(position = "dodge") +
  theme_bcc() +
  theme(
    legend.position = "top"
  ) +
  labs(
    y = "",
    x = "Population Percentage",
    caption = "Source: ONS 2021 Census"
  ) +
  scale_fill_manual(
    values = unname(unlist(bcc_cols(1,3)))
  ) +
  scale_x_continuous(
    expand = c(0,0),
    labels = scales::percent
  )
  
ggsave(plot = eth_plt, filename = "output/ethnicity.png",
       width = 8, height = 6)