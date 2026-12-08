SHELL := /bin/bash

.PHONY: all clean

all: output/report.html

clean:
	rm -rf derived_data
	rm -rf figures
	rm -rf output

## filters to westbrook's regular season games that he played
derived_data/westbrook_games.csv:\
  data/PlayerStatisticsExtended.csv\
  code/utils.R\
  code/clean_data.R
	Rscript code/clean_data.R

## points, rebounds and assists per game and per 36 by season
figures/career_evolution.png figures/career_evolution_per36.png:\
  derived_data/westbrook_games.csv\
  code/utils.R\
  code/career_evolution.R
	Rscript code/career_evolution.R

## role, efficiency and shot profile by season
figures/style_evolution.png:\
  derived_data/westbrook_games.csv\
  code/utils.R\
  code/efficiency.R
	Rscript code/efficiency.R

## team win % with vs without a triple-double, overall and by team
figures/td_win_overall.png figures/td_win_by_team.png:\
  derived_data/westbrook_games.csv\
  code/utils.R\
  code/triple_doubles.R
	Rscript code/triple_doubles.R

## performance against each opponent relative to season averages
figures/opponent_heatmap.png:\
  derived_data/westbrook_games.csv\
  code/utils.R\
  code/opponents.R
	Rscript code/opponents.R

## logistic regression vs AdaBoost, and AdaBoost variable importance
figures/roc_curves.png figures/variable_importance.png:\
  derived_data/westbrook_games.csv\
  code/utils.R\
  code/models.R
	Rscript code/models.R

## final report
output/report.html:\
  report.Rmd\
  figures/career_evolution.png figures/career_evolution_per36.png\
  figures/style_evolution.png\
  figures/td_win_overall.png figures/td_win_by_team.png\
  figures/opponent_heatmap.png\
  figures/roc_curves.png figures/variable_importance.png
	Rscript -e "rmarkdown::render('report.Rmd', output_file = 'report.html', output_dir = 'output')"
