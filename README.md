# Simpson's Paradox in Road Safety

### DATA 607 - Data Science in Context

**Author:** Mohd Afwan Shaikh  
**Institution:** CUNY School of Professional Studies  
**Program:** MS in Data Science

## Project Overview

This project investigates Simpson's Paradox through
real-world road safety statistics, examining how
aggregated data can produce misleading conclusions
when important explanatory variables are overlooked.

## Live Presentation

- [GitHub Pages Presentation](https://afwans.github.io/DATA-607-Data-Science-in-Context/)
- [RPubs Presentation](https://rpubs.com/AfwanS/simpsons-paradox-road-safety)

## Research Questions

- How do accident and fatal crash rates differ by sex?
- Does controlling for age reverse the observed relationship?
- How does annual driving distance affect accident rates?
- What are the implications for data-driven decision-making?

## Data Sources

### Modern United States Data

Insurance Institute for Highway Safety (IIHS),
using Fatality Analysis Reporting System (FARS) data.

https://www.iihs.org/research-areas/fatality-statistics/detail/males-and-females

### Historical United Kingdom Research

Forsyth, Maycock and Sexton (1995), reproduced in
The Handbook of Road Safety Measures (2009),
Figure 4.2.

Historical mileage-specific values are approximate
visual digitizations of the published graph.

## Key Findings

| Analysis | Reversal Detected |
|---|---|
| Fatal crash rates by age | No |
| Occupant death rates by age | No |
| Speeding percentages by age | No |
| Historical mileage comparison | Yes, in digitized curves |

The historical example illustrates how accounting
for annual driving distance can reverse the
direction of a statistical comparison.

## Technologies Used

- R
- RStudio
- R Markdown
- ioslides
- rvest
- ggplot2
- readr
- knitr

## Project Structure

    DATA-607-Data-Science-in-Context/
    |-- README.md
    |-- .gitignore
    |-- simpsons_paradox.R
    |-- simpsons_paradox_mileage.R
    |-- Simpsons_Paradox_DATA607.Rmd
    |-- Simpsons_Paradox_DATA607.html
    |-- index.html
    |-- data/
    |   |-- raw/
    |   |-- processed/
    |-- figures/

## Reproducing the Analysis

Install the required R packages:

    install.packages(c(
      "rvest",
      "readr",
      "ggplot2",
      "rmarkdown",
      "knitr"
    ))

Run the analysis scripts from the project directory:

    source("simpsons_paradox.R")
    source("simpsons_paradox_mileage.R")

Generate the presentation:

    rmarkdown::render("Simpsons_Paradox_DATA607.Rmd")

## Limitations

- Historical graph readings are approximate estimates.
- Original subgroup exposure weights are unavailable.
- Published aggregate rates cannot be independently
  reconstructed from the digitized points.
- Historical UK accident rates and modern US fatal
  crash statistics measure different outcomes.
- The analysis is descriptive, not causal.

## Business Applications

The findings demonstrate the importance of controlling
for explanatory variables in insurance risk assessment,
public policy, transportation safety and business analytics.

## Academic Purpose

Developed for DATA 607 at CUNY SPS.

Original data and research remain subject to their
respective source terms and attribution requirements.

