source("code/utils.R")

## creating directory
ensure_directory("figures")

## loading games
games <- read_csv("derived_data/westbrook_games.csv")

## advanced season statistics
seasons <- games %>%
  group_by(season) %>%
  summarize(`Minutes per game` = mean(numMinutes),
            `Usage %` = weighted.mean(usagePercentage, numMinutes),
            `Assist %` = weighted.mean(assistPercentage, numMinutes),
            `% of FGM unassisted` = weighted.mean(percentUnassistedFieldGoalsMade,
                                                  fieldGoalsMade),
            `TS%` = sum(points) / (2 * (sum(fieldGoalsAttempted) +
                                          0.44 * sum(freeThrowsAttempted))),
            `3P%` = sum(threePointersMade) / sum(threePointersAttempted),
            `FT%` = sum(freeThrowsMade) / sum(freeThrowsAttempted),
            `Turnovers per 100 plays` = weighted.mean(teamTurnoverPercentage, numMinutes),
            `% of points: paint` = sum(pointsInPaint) / sum(points),
            `% of points: mid-range` = weighted.mean(percentPoints2PointMidRange, points),
            `% of points: threes` = 3 * sum(threePointersMade) / sum(points),
            `% of points: free throws` = sum(freeThrowsMade) / sum(points))

## reshaping data for plotting
lookup <- tibble(stat = names(seasons)[-1],
                 theme = rep(c("Role", "Efficiency", "Shot profile"), each = 4))
seasons_long <- seasons %>%
  pivot_longer(-season, names_to = "stat", values_to = "value") %>%
  left_join(lookup, by = "stat") %>%
  mutate(value = ifelse(stat %in% c("Minutes per game",
                                    "Turnovers per 100 plays"), value, value * 100),
         x = match(season, seasons$season),
         stat = factor(stat, levels = lookup$stat))

## median across seasons as reference
medians <- seasons_long %>%
  group_by(stat) %>%
  summarize(median = median(value))

## plotting
p <- ggplot(seasons_long, aes(x, value)) +
  geom_hline(data = medians, aes(yintercept = median), linetype = "dashed", color = "grey") +
  geom_line(aes(color = theme)) +
  geom_point(aes(color = theme), size = 1) +
  facet_wrap(~ stat, ncol = 4, scales = "free_y") +
  scale_x_continuous(breaks = seq(1, nrow(seasons), 3),
                     labels = seasons$season[seq(1, nrow(seasons), 3)]) +
  scale_color_manual(values = c("Role" = "blue", "Efficiency" = "orange",
                                "Shot profile" = "green")) +
  labs(title = "Westbrook's role, efficiency and shot profile by season",
       subtitle = "Dashed lines represent medians across seasons",
       x = "Season", y = NULL, color = NULL) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        panel.grid.minor = element_blank(),
        legend.position = "top")
# storing
ggsave("figures/style_evolution.png", p, width = 12, height = 8.5)
