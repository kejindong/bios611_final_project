## cleaning environment
rm(list = ls())

## loading libraries
library(tidyverse)

## ensuring directory
ensure_directory <- function(directory)
{
  if (!dir.exists(directory))
  {
    dir.create(directory)
  }
}

## standardizing teams
standardize_team <- function(city, name)
{
  team <- trimws(paste(city, name))
  case_when(
    is.na(city) | is.na(name) ~ NA_character_,
    # Charlotte
    team == "Charlotte Bobcats" ~ "Charlotte Hornets",
    # New Orleans
    team == "New Orleans Hornets" ~ "New Orleans Pelicans",
    # Brooklyn
    team == "New Jersey Nets" ~ "Brooklyn Nets",
    # Los Angeles Clippers
    team == "LA Clippers" ~ "Los Angeles Clippers",
    # Los Angeles Lakers
    team == "LA Lakers" ~ "Los Angeles Lakers",
    # keep all other teams unchanged
    TRUE ~ team
  )
}

## shading for graphs by team
team_bands <- function(games)
{
  abbr <- c("Oklahoma City Thunder" = "OKC", "Houston Rockets" = "HOU",
            "Washington Wizards" = "WAS", "Los Angeles Lakers" = "LAL",
            "Los Angeles Clippers" = "LAC", "Denver Nuggets" = "DEN",
            "Sacramento Kings" = "SAC")
  games %>%
    group_by(season) %>%
    summarize(team = paste(abbr[unique(playerTeam)], collapse = "/\n")) %>%
    mutate(x = row_number(), block = cumsum(team != lag(team, default = ""))) %>%
    group_by(block, team) %>%
    summarize(xmin = min(x) - 0.5, xmax = max(x) + 0.5, .groups = "drop") %>%
    mutate(shade = block %% 2 == 0)
}
