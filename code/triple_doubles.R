source("code/utils.R")

## creating directory
ensure_directory("figures")

## loading games
games <- read_csv("derived_data/westbrook_games.csv")

## labeling triple-doubles and ordering teams
games <- games %>%
  mutate(triple_double = ifelse(tripleDouble == 1, "Triple-double", "No triple-double"),
         team = factor(playerTeam, levels = unique(playerTeam)))

## overall win rates
overall <- games %>%
  group_by(triple_double) %>%
  summarize(games = n(),
            wins = sum(win),
            win_pct = wins / games)

## 95% confidence intervals
overall <- overall %>%
  mutate(lower = NA, upper = NA)
for (i in 1:nrow(overall))
{
  ci <- binom.test(overall$wins[i], overall$games[i])$conf.int
  overall$lower[i] <- ci[1]
  overall$upper[i] <- ci[2]
}

## win rates by team
by_team <- games %>%
  group_by(team, triple_double) %>%
  summarize(games = n(),
            wins = sum(win),
            win_pct = wins / games,
            .groups = "drop")

## 95% confidence intervals
by_team <- by_team %>%
  mutate(lower = NA, upper = NA)
for (i in 1:nrow(by_team))
{
  ci <- binom.test(by_team$wins[i], by_team$games[i])$conf.int
  by_team$lower[i] <- ci[1]
  by_team$upper[i] <- ci[2]
}

## plotting overall
p_overall <- ggplot(overall, aes(triple_double, win_pct, fill = triple_double)) +
  geom_col(width = 0.6) +
  geom_errorbar(aes(ymin = lower, ymax = upper), width = 0.15) +
  geom_text(aes(y = -0.04, label = paste0("n=", games)), size = 3) +
  scale_y_continuous(labels = scales::percent) +
  scale_fill_manual(values = c("Triple-double" = "blue",
                               "No triple-double" = "red")) +
  labs(title = "Team win percentage with and without a triple-double",
       subtitle = "95% confidence intervals",
       x = NULL, y = "Team win percentage", fill = NULL) +
  theme_minimal() +
  theme(legend.position = "none")
# storing
ggsave("figures/td_win_overall.png", p_overall, width = 7, height = 5)

## plotting by team
p_team <- ggplot(by_team, aes(team, win_pct, fill = triple_double)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  geom_errorbar(aes(ymin = lower, ymax = upper),
                position = position_dodge(width = 0.8), width = 0.2) +
  geom_text(aes(y = -0.04, label = paste0("n=", games)),
            position = position_dodge(width = 0.8), size = 3) +
  scale_y_continuous(labels = scales::percent) +
  scale_fill_manual(values = c("Triple-double" = "blue",
                               "No triple-double" = "red")) +
  labs(title = "Team win percentage with and without a triple-double, by team",
       subtitle = "95% confidence intervals",
       x = NULL, y = "Team win percentage", fill = NULL) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "bottom")
# storing
ggsave("figures/td_win_by_team.png", p_team, width = 10, height = 5)
