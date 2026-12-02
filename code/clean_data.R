source("code/utils.R")

## reading data
players <- read_csv("data/PlayerStatistics.csv")

## filtering to westbrook's regular season games
westbrook <- players %>%
  filter(personId == 201566, gameType %in% c("Regular Season", 
    "NBA Emirates Cup"), !is.na(numMinutes)) %>%
  arrange(gameDateTimeEst)

## standardizing teams
westbrook <- westbrook %>%
  mutate(playerTeam = standardize_team(playerteamCity, playerteamName),
    opponentTeam = standardize_team(opponentteamCity, opponentteamName))

## keeping only relevant columns
westbrook <- westbrook %>% 
  select(playerTeam, opponentTeam, win:plusMinusPoints)

## saving
ensure_directory("derived_data")
write_csv(westbrook, "derived_data/westbrook_games.csv")
