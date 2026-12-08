source("code/utils.R")

## creating directory
ensure_directory("derived_data")

## reading data
players <- read_csv("data/PlayerStatisticsExtended.csv")

## filtering to westbrook's regular season games
westbrook <- players %>%
  filter(personId == 201566, gameType %in% c("Regular Season",
    "NBA Emirates Cup"), !is.na(numMinutes)) %>%
  arrange(gameDateTimeEst)

## standardizing teams
westbrook <- westbrook %>%
  mutate(playerTeam = standardize_team(playerteamCity, playerteamName),
         opponentTeam = standardize_team(opponentteamCity, opponentteamName))

## creating season column
westbrook <- westbrook %>%
  mutate(season_start = 2000 + as.numeric(substr(gameId, 2, 3)),
         season = paste0(season_start, "-", substr(season_start + 1, 3, 4)))

## keeping only relevant columns
westbrook <- westbrook %>%
  select(playerTeam, opponentTeam, season, win, home, numMinutes:percentTeamPoints)
# storing
write_csv(westbrook, "derived_data/westbrook_games.csv")
