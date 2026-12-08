source("code/utils.R")
library(gbm)
library(pROC)

## creating directory
ensure_directory("figures")

## loading games
games <- read_csv("derived_data/westbrook_games.csv")

## predictors
features <- c("numMinutes", "points", "reboundsOffensive", "reboundsDefensive",
  "assists", "steals", "blocks", "turnovers", "foulsPersonal", "blocksAgainst",
  "foulsAgainst", "fieldGoalsAttempted", "threePointersAttempted", "freeThrowsAttempted",
  "fieldGoalsPercentage", "effectiveFieldGoalPercentage", "trueShootingPercentage",
  "usagePercentage", "assistRatio", "teamTurnoverPercentage",
  "percentFieldGoalAttempts3Point", "pointsInPaint", "pointsFastBreak",
  "pointsSecondChance", "pointsOffTurnovers", "home", "pace")
model_data <- games %>% select(all_of(features), win)

## shuffling data and creating 5 folds
set.seed(611)
model_data <- model_data[sample(nrow(model_data)), ]
model_data$fold <- rep(1:5, length.out = nrow(model_data))

## 5-fold CV
predictions <- tibble()
importance <- tibble()
for (k in 1:5)
{
  # train-test split
  train <- model_data %>% filter(fold != k) %>% select(-fold)
  test <- model_data %>% filter(fold == k) %>% select(-fold)

  # fitting logistic regression
  logistic <- glm(win ~ ., data = train, family = binomial)

  # fitting AdaBoost (with tuning)
  ada <- gbm(win ~ ., data = as.data.frame(train),
             distribution = "adaboost",
             n.trees = 3000,
             interaction.depth = 3,
             shrinkage = 0.01,
             bag.fraction = 0.8,
             cv.folds = 5,
             n.cores = 1)
  best_iter <- gbm.perf(ada, method = "cv", plot.it = FALSE)

  # predicting
  fold_predictions <- tibble(fold = k,
                             win = test$win,
                             `Logistic regression` = predict(logistic, test, type = "response"),
                             AdaBoost = predict(ada, test, n.trees = best_iter, type = "response"))
  predictions <- bind_rows(predictions, fold_predictions)

  # variable importance
  fold_importance <- as_tibble(summary(ada, n.trees = best_iter, plotit = FALSE)) %>%
    rename(feature = var, importance = rel.inf) %>%
    mutate(fold = k, change = 0)

  # direction of association
  for (f in features)
  {
    low_data <- test
    high_data <- test
    low_data[[f]] <- quantile(train[[f]], 0.1)
    high_data[[f]] <- quantile(train[[f]], 0.9)
    low_prob <- mean(predict(ada, low_data, n.trees = best_iter, type = "response"))
    high_prob <- mean(predict(ada, high_data, n.trees = best_iter, type = "response"))
    fold_importance$change[fold_importance$feature == f] <- high_prob - low_prob
  }
  importance <- bind_rows(importance, fold_importance)
}
predictions <- predictions %>%
  pivot_longer(-c(fold, win), names_to = "model", values_to = "prob")

## model performance
metrics <- predictions %>%
  group_by(model) %>%
  summarize(auc = as.numeric(auc(win, prob, levels = c(0, 1))),
            accuracy = mean((prob >= 0.5) == win)) %>%
  add_row(model = "Baseline (always win)", auc = 0.5,
          accuracy = mean(model_data$win))
print(metrics)

## logistic regression roc
roc_logistic <- roc(win ~ prob, data = filter(predictions, model == "Logistic regression"),
                    levels = c(0, 1))

## AdaBoost roc
roc_ada <- roc(win ~ prob, data = filter(predictions, model == "AdaBoost"),
               levels = c(0, 1))

## roc curves
p_roc <- ggroc(list("Logistic regression" = roc_logistic,
                    "AdaBoost" = roc_ada), legacy.axes = TRUE) +
  geom_abline(linetype = "dashed", color = "grey") +
  coord_equal() +
  labs(title = "ROC curves from 5-fold cross-validation",
       x = "False positive rate", y = "True positive rate",
       color = NULL) +
  theme_minimal()
# storing
ggsave("figures/roc_curves.png", p_roc, width = 9, height = 6)

## average variable importance across folds
importance_summary <- importance %>%
  group_by(feature) %>%
  summarize(mean_importance = mean(importance),
            mean_change = mean(change)) %>%
  mutate(direction = ifelse(mean_change >= 0, "Positive", "Negative")) %>%
  arrange(desc(mean_importance))

## plotting variable importance
p_importance <- ggplot(importance_summary,
                       aes(mean_importance, reorder(feature, mean_importance),
                           fill = direction)) +
  geom_col() +
  scale_fill_manual(values = c("Positive" = "blue", "Negative" = "red")) +
  labs(title = "Average variable importance from AdaBoost",
       x = "Mean relative importance", y = NULL, fill = "Association") +
  theme_minimal()
# storing
ggsave("figures/variable_importance.png", p_importance, width = 8, height = 7)
