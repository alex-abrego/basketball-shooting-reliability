# Beyond the Percentage: A Statistical Analysis of Three-Point Shooting Reliability

## Project Overview

Three-point shooting percentage is one of the most common statistics used to evaluate a basketball player's shooting ability. However, the percentage alone tells us very little about how confident we should be in that evaluation. Is a player shooting 40% on 100 attempts a better shooter than a player shooting 37% on 500 attempts? How much of an improvement in shooting percentage reflects an actual change in ability rather than random variation?

This project explores these questions through probability theory, statistical inference, empirical reliability analysis, and Bayesian estimation. The goal is to better understand the information contained within observed shooting percentages and determine whether accounting for statistical uncertainty can improve player evaluation and predictions of future shooting performance.

Rather than trying to establish a single number of attempts at which shooting percentage becomes reliable, this study approaches reliability through three related statistical concepts:

- **Precision:** How much uncertainty surrounds an individual player's shooting estimate?
- **Repeatability:** How consistent is a player's shooting performance across separate samples?
- **Predictability:** How accurately can historical shooting performance predict future outcomes?

## Research Objectives

The primary objectives of this project are to:

- Quantify the sampling variability associated with three-point shooting percentages.
- Determine how estimation uncertainty changes as players accumulate more attempts.
- Evaluate shooting repeatability within and across seasons.
- Investigate regression to the mean following unusually strong or poor shooting performances, particularly over smaller samples.
- Compare conventional shooting percentage with fixed-prior and empirical Bayes estimators.
- Evaluate whether statistical shrinkage improves predictions of future shooting performance.
- Incorporate statistical uncertainty into practical player evaluations and comparisons.

## Study Scope and Data

The initial study will focus on NBA regular-season player-game box score data from the 2019–20 through 2025–26 seasons. Historical data will initially be collected through the `hoopR` R package, subject to verification of its coverage and completeness.

Following the completion of the NBA study, the methodology will be extended to NCAA Division I men's basketball to examine how shooting reliability differs across the two competitive environments.

Because the analysis relies on box score data, shooting ability will be evaluated in terms of a player's underlying conversion probability given their observed shooting opportunities. The study does not attempt to isolate shooting talent from factors such as shot difficulty, defensive pressure, or offensive role.

## Statistical Methodology

| Statistical area | Methods and applications |
|---|---|
| Probability theory | Bernoulli and binomial distributions, sampling distributions, law of large numbers, central limit theorem |
| Statistical simulation | Monte Carlo simulation, sampling variability, interval coverage, bias-variance trade-off |
| Statistical estimation | Maximum likelihood estimation, confidence intervals, sample-size analysis |
| Hypothesis testing | Binomial tests, proportion comparisons, multiple-testing adjustments |
| Reliability analysis | Split-sample correlations, regression to the mean, season-to-season repeatability, bootstrap resampling |
| Bayesian estimation | Beta-Binomial models, fixed-prior estimation, empirical Bayes, posterior uncertainty |
| Predictive validation | Expanding-window validation, chronological held-out testing, forecast accuracy and calibration |

Predictive models will be developed using the 2019–20 through 2023–24 seasons, with the 2024–25 and 2025–26 seasons reserved for final held-out evaluation.

The effectiveness of alternative estimators will be evaluated against raw shooting percentage and other historical shooting baselines.

## Basketball Applications

Beyond the statistical analysis, this project aims to address several practical questions relevant to scouting, player evaluation, and roster construction:

- How should players with limited shooting attempts be evaluated?
- How much confidence should be placed in an apparent shooting improvement or decline?
- Which players have sufficient statistical evidence to be considered above-average shooters?
- How do adjusted shooting estimates change our evaluation of individual players?
- Can we make more informed predictions about a player's future shooting performance?

The intention is not to replace conventional shooting statistics, but to provide additional context for interpreting them.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| R / RStudio | Statistical analysis and development |
| Quarto | Research documentation and reproducible analysis |
| hoopR | Historical basketball data collection |
| SQL / DuckDB | Data preparation and querying |
| Parquet | Data storage |
| renv | Dependency management and reproducibility |
| Git / GitHub | Version control |

## Research Documentation

The research design and supporting documentation are available below:

- [Literature Review](docs/literature_review.qmd) — An examination of existing research on shooting reliability, statistical shrinkage, and predictive performance.
- [Research Design and Protocol](docs/research_design.qmd) — The research questions, hypotheses, statistical methodology, validation framework, and anticipated limitations of the study.
- [References](references.bib) — Bibliography of sources used throughout the research.

Additional analytical documents, data documentation, and a final research manuscript will be added as the project progresses.

## Project Status

**Currently in development — Research Design and Project Setup**

The initial literature review and research protocol have been developed. The next stage of the project will focus on historical data collection, validation, and preparation.

## Author

Alexander Abrego

Independent research project focused on the application of statistical methods to basketball analytics.