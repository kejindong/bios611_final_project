source("code/utils.R")

## creating directory
ensure_directory("figures")

## loading games
games <- read_csv("derived_data/westbrook_games.csv")

## differences from season averages
games <- games %>%
  group_by(season) %>%
  mutate(pts_diff = points - mean(points),
         reb_diff = reboundsTotal - mean(reboundsTotal),
         ast_diff = assists - mean(assists),
         ts_diff = 100 * (trueShootingPercentage - mean(trueShootingPercentage)),
         win_diff = 100 * (win - mean(win))) %>%
  ungroup()

## average difference against each opponent
opp <- games %>%
  group_by(opponentTeam) %>%
  summarize(games = n(),
            Points = mean(pts_diff),
            Rebounds = mean(reb_diff),
            Assists = mean(ast_diff),
            `TS%` = mean(ts_diff),
            `Team win %` = mean(win_diff))

## standard deviations
sds <- games %>%
  summarize(Points = sd(pts_diff),
            Rebounds = sd(reb_diff),
            Assists = sd(ast_diff),
            `TS%` = sd(ts_diff),
            `Team win %` = sd(win_diff)) %>%
  pivot_longer(everything(), names_to = "stat", values_to = "sd")

## standardizing differences
heat <- opp %>%
  pivot_longer(-c(opponentTeam, games), names_to = "stat", values_to = "diff") %>%
  left_join(sds, by = "stat") %>%
  mutate(z = diff / sd,
         label = paste0(opponentTeam, " (", games, ")"))

## ordering opponents
opp_order <- heat %>%
  filter(stat != "Team win %") %>%
  group_by(label) %>%
  summarize(score = mean(z)) %>%
  arrange(score)
heat <- heat %>%
  mutate(label = factor(label, levels = opp_order$label),
         stat = factor(stat, levels = c("Points", "Rebounds", "Assists",
                                        "TS%", "Team win %")))

## plotting
p <- ggplot(heat, aes(stat, label, fill = z)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%+.1f", diff)), size = 3) +
  scale_fill_gradient2(low = "red", mid = "white", high = "blue") +
  labs(title = "Westbrook's performance against each opponent",
       subtitle = "Differences relative to season averages; games played in parentheses",
       x = NULL, y = NULL, fill = "Standardized\ndifference") +
  theme_minimal() +
  theme(panel.grid = element_blank())
# storing
ggsave("figures/opponent_heatmap.png", p, width = 9, height = 9)
