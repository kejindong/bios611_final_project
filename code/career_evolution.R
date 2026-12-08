source("code/utils.R")

## creating directory
ensure_directory("figures")

## loading games
games <- read_csv("derived_data/westbrook_games.csv")

## season averages
seasons <- games %>%
  group_by(season) %>%
  summarize(minutes_pg = mean(numMinutes),
            points_pg = mean(points),
            rebounds_pg = mean(reboundsTotal),
            assists_pg = mean(assists))

## plotting major season statistics
bands <- team_bands(games)
season_long <- seasons %>%
  select(season, Points = points_pg, Rebounds = rebounds_pg, Assists = assists_pg) %>%
  pivot_longer(-season, names_to = "stat", values_to = "per_game") %>%
  mutate(x = match(season, seasons$season))
p1 <- ggplot(season_long, aes(x, per_game, color = stat)) +
  geom_rect(data = filter(bands, shade), aes(xmin = xmin, xmax = xmax,
            ymin = -Inf, ymax = Inf), inherit.aes = FALSE, fill = "grey") +
  geom_text(data = bands, aes(x = (xmin + xmax) / 2, y = Inf, label = team),
            inherit.aes = FALSE, vjust = 1.3, size = 3) +
  geom_line() +
  geom_point() +
  scale_x_continuous(breaks = seq_along(seasons$season), labels = seasons$season) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
  labs(title = "Westbrook's points, rebounds and assists per game by season",
       x = "Season", y = "Per game", color = NULL) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
# storing
ggsave("figures/career_evolution.png", p1, width = 9, height = 5)

## plotting major season statistics (PER36)
season_long_per36 <- seasons %>%
  mutate(Points = points_pg / minutes_pg * 36,
         Rebounds = rebounds_pg / minutes_pg * 36,
         Assists = assists_pg / minutes_pg * 36) %>%
  select(season, Points, Rebounds, Assists) %>%
  pivot_longer(-season, names_to = "stat", values_to = "per_36") %>%
  mutate(x = match(season, seasons$season))
p2 <- ggplot(season_long_per36, aes(x, per_36, color = stat)) +
  geom_rect(data = filter(bands, shade), aes(xmin = xmin, xmax = xmax,
            ymin = -Inf, ymax = Inf), inherit.aes = FALSE, fill = "grey") +
  geom_text(data = bands, aes(x = (xmin + xmax) / 2, y = Inf, label = team),
            inherit.aes = FALSE, vjust = 1.3, size = 3) +
  geom_line() +
  geom_point() +
  scale_x_continuous(breaks = seq_along(seasons$season), labels = seasons$season) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
  labs(title = "Westbrook's points, rebounds and assists per 36 by season",
       x = "Season", y = "Per 36", color = NULL) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
# storing
ggsave("figures/career_evolution_per36.png", p2, width = 9, height = 5)
