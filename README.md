# The Evolution of Russell Westbrook

## Overview

Russell Westbrook is one of the most accomplished and polarizing players in NBA history. Despite his individual achievements, he has often been criticized for not contributing to winning basketball. This project uses every regular-season game he has played in to examine the evolution of his career through data visualization and classification models. It aims to answer four questions:

1. How did his production, role, efficiency and shot profile change over his career?
2. Does his team win more often when he has a triple-double?
3. Which opponents did he play best and worst against?
4. How well do his box-score statistics classify wins and losses, and which ones matter most?

There are several limitations. The data are observational and do not account for factors such as teammate performance and opponent strength, so the results should be interpreted as associations and not causal relationships. The models also classify games that have already been played, rather than predict future ones.

## Data

### Data Source

The data come from the *NBA Dataset: Box Scores and Stats (1947 - Today)* on Kaggle. This project only uses `PlayerStatisticsExtended.csv`, which contains traditional box-score statistics and advanced performance metrics for each player in each game. The data are filtered to Westbrook's regular-season games.

### Variables

The main variables used in the analysis are:

| Variable | Description |
|---|---|
| `season` | NBA season of the game |
| `playerTeam`, `opponentTeam` | Westbrook's team and the opposing team |
| `win` | Game outcome (1 = win, 0 = loss) |
| `numMinutes` | Minutes played |
| `points`, `reboundsTotal`, `assists` | Traditional box-score statistics |
| `tripleDouble` | Whether Westbrook recorded a triple-double (1 = yes, 0 = no) |
| `trueShootingPercentage` | Overall shooting efficiency, accounting for twos, threes, and free throws |

There are 92 possible predictors in total, but many overlap or contain outcome leakage. The classification models use 27 of them, which are listed in `code/models.R`.

## Project Structure

After downloading the data and running the analysis, the project is organized as follows:

```text
bios611_final_project/
|
|-- Dockerfile
|-- Makefile
|-- README.md
|-- start.sh
|-- report.Rmd
|
|-- code/
|   |-- utils.R
|   |-- clean_data.R
|   |-- career_evolution.R
|   |-- efficiency.R
|   |-- triple_doubles.R
|   |-- opponents.R
|   |-- models.R
|
|-- data/
|   |-- PlayerStatisticsExtended.csv
|
|-- derived_data/
|   |-- westbrook_games.csv
|
|-- figures/
|   |-- career_evolution.png
|   |-- career_evolution_per36.png
|   |-- style_evolution.png
|   |-- td_win_overall.png
|   |-- td_win_by_team.png
|   |-- opponent_heatmap.png
|   |-- roc_curves.png
|   |-- variable_importance.png
|
|-- output/
|   |-- report.html
```

### File and Directory Descriptions

| File or Directory | Description |
| --- | --- |
| `Dockerfile` | Defines the environment and required R packages. |
| `Makefile` | Runs the R scripts and generates the final report. |
| `start.sh` | Builds the Docker image and starts the container. |
| `report.Rmd` | R Markdown file for the final report. |
| `code/` | R scripts for data cleaning, analysis, visualization, and modeling. |
| `data/` | Original dataset downloaded from Kaggle. |
| `derived_data/` | Cleaned dataset. |
| `figures/` | Generated figures used in the report. |
| `output/` | Final HTML report. |

### R Scripts

| Script | Purpose |
| --- | --- |
| `utils.R` | Defines functions shared by the other scripts. |
| `clean_data.R` | Filters and cleans the original dataset. |
| `career_evolution.R` | Examines career trends in points, rebounds, and assists, both per game and per 36 minutes. |
| `efficiency.R` | Examines changes in role, efficiency, and shot profile throughout his career. |
| `triple_doubles.R` | Compares team win percentage in games with and without a triple-double. |
| `opponents.R` | Compares performance against each opponent relative to his season averages. |
| `models.R` | Fits logistic regression and AdaBoost models and examines variable importance. |

**Note:** The `data/`, `derived_data/`, and `figures/` directories are not on GitHub. The original dataset must be downloaded manually, and `make` generates the other two.

## Installation

### 1. Prerequisites

Git and Docker must be installed before running the project.

### 2. Clone the Repository

Open a terminal and clone the repository, replacing `DIRECTORY` with a directory of your choice:

```bash
cd ~/DIRECTORY
git clone https://github.com/kejindong/bios611_final_project.git
cd bios611_final_project
```

Run all of the following commands from the project directory.

### 3. Download the Data

Create a directory named `data`:

```bash
mkdir -p data
```

Then download `PlayerStatisticsExtended.csv` from Kaggle and place it in `data`:

<https://www.kaggle.com/datasets/eoinamoore/historical-nba-data-and-player-box-scores>

No other files are needed.

### 4. Build the Docker Image

Make sure Docker is running, then build the image:

```bash
docker build . -t bios611_final_project
```

The image is based on `amoselb/rstudio-m1` and adds the `gbm` and `pROC` packages. This base image is designed for Macs with the M series chips, so you may need to change the `Dockerfile` to match your operating system.

## Usage

### 1. Start the Docker Container

```bash
docker run --rm -it \
  -p 8787:8787 \
  -v "$(pwd):/home/rstudio/work" \
  -e PASSWORD=yourpassword \
  bios611_final_project
```

Replace `yourpassword` with a password of your choice.

Alternatively, the provided shell script builds the image and starts the container in one step, with the password set to `password`:

```bash
bash start.sh
```

### 2. Open RStudio

Once the container is running, go to <http://localhost:8787> and log in with:

- **Username:** `rstudio`
- **Password:** the password set when starting the container

In the RStudio Files panel, navigate to the `work` directory. Click *More* and select *Set as Working Directory*.

### 3. Run the Analysis

Run all commands in the RStudio Terminal tab. 

Switch to the `work` directory:

```bash
cd work
```

To run all the analyses to generate the final report, run `make`:

```bash
make
```

To delete all generated files and start over, run:

```bash
make clean
```

To regenerate the final report, run:

```bash
make
```

## Results

The final report is saved at `output/report.html`, the figures in `figures/`, and the cleaned dataset in `derived_data/`.
