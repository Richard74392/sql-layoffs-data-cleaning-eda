# sql-layoffs-data-cleaning-eda
SQL project cleaning and analyzing a real-world tech layoffs dataset — includes deduplication, standardization, and exploratory analysis with a Tableau dashboard.

# Tech Layoffs: Data Cleaning & Exploratory Analysis (SQL)

## Overview
This project cleans and analyzes a real-world dataset of tech industry layoffs (2020–2023), sourced from a public [Kaggle dataset](https://www.kaggle.com/datasets/swaptr/layoffs-2022). The goal was to take messy, duplicated, inconsistently formatted raw data and turn it into a clean, analysis-ready dataset — then explore it for trends in layoff volume, timing, industry, and company funding.

The project is split into two parts:
- `data_cleaning.sql` — deduplication, standardization, null handling
- `eda.sql` — exploratory analysis, including custom queries beyond basic aggregation

An interactive dashboard summarizing 3 of the analysis findings was also built in Tableau (see `layoffs_dashboard.pdf`).

## Data Cleaning Process
- **Removed duplicates** using `ROW_NUMBER()` partitioned across all relevant columns, since the dataset had no unique identifier.
- **Standardized text fields**: trimmed whitespace from company names, unified inconsistent industry naming (e.g. "Crypto", "Crypto Currency", "CryptoCurrency" → "Crypto"), and fixed a character encoding bug where non-English characters had been corrupted (e.g. "DÃ¼sseldorf" → "Düsseldorf").
- **Converted date formats** from text to a proper `DATE` type to enable time-based analysis.
- **Handled missing data**: backfilled missing `industry` values using other rows from the same company, and removed rows with no usable layoff metrics (both `total_laid_off` and `percentage_laid_off` were NULL, making them unusable for analysis).
- **Validated the cleaning process** with a row-count check comparing the original and cleaned tables.

## Key Findings

**Layoffs by industry:** Consumer (45,182) and Retail (43,613) were hit hardest, followed by Other (36,289), Transportation (33,748), and Finance (28,344).

**Companies with the most layoffs overall:** Amazon led with 18,150 people laid off, followed by Google (12,000), Meta (11,000), Salesforce (10,090), and Microsoft (10,000).

**Layoffs relative to funding raised:** When measuring layoffs per million dollars raised, several large public companies (Microsoft, Google, Cisco) topped the list. This is a bit misleading at face value — for long-established public companies, `funds_raised_millions` in this dataset likely reflects an early or legacy funding round rather than the company's actual current scale, which inflates their ratio. This metric is more meaningful for startups still close to their reported funding, where a high ratio genuinely signals a company laying off a large share of its workforce relative to what it raised.

**Layoff severity by company stage:** Seed-stage companies had the highest average layoff percentage, consistent with the idea that early-stage, less-funded companies are more likely to make deep, company-wide cuts when they run into trouble, compared to more established companies that can absorb losses with smaller proportional cuts.

**Timing:** A 3-month moving average of monthly layoffs peaked around **January 2023**, aligning with the broader wave of major tech layoff announcements in late 2022/early 2023.

## Tools Used
- **MySQL** — data cleaning and analysis
- **Tableau Public** — dashboard visualization

## Dashboard
See `layoffs_dashboard.pdf` for the visualized breakdown of layoffs-per-million-raised by company, average layoff % by stage, and the 3-month moving average trend.

## Files
- `data_cleaning.sql` — full data cleaning script
- `eda.sql` — exploratory analysis queries
- `layoffs_dashboard.pdf` — Tableau dashboard export
