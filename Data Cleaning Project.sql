-- Data Cleaning

USE world_layoffs;
SELECT *
FROM world_layoffs.layoffs;

-- 1. Remove Duplicates 
-- 2. Standardize Data
-- 3. Null Values or blank values
-- 4. Remove Any Columns or Rows


# Create a copy of the original table to work from
DROP TABLE IF EXISTS layoffs_staging;
CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

-- 1. Remove Duplicates
DROP TABLE IF EXISTS layoffs_staging2;
CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` DECIMAL(5,2),
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, 
percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

#Duplicates successfully removed
DELETE 
FROM layoffs_staging2
WHERE row_num > 1;

SELECT *
FROM layoffs_staging2;

-- 2. Standardizing Data

#Ensure there are no extra spaces
SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company= TRIM(company);

#Ensure similar industries have the same name
SELECT DISTINCT industry
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET industry = "Crypto"
WHERE industry LIKE "Crypto%";

#Check for inconsistent location naming
SELECT DISTINCT location
FROM layoffs_staging2
ORDER BY 1;

#Fix encoding issue: "Ã¼" is a mis-encoded "ü" (e.g. DÃ¼sseldorf should be Düsseldorf)
UPDATE layoffs_staging2
SET location = REPLACE(location, 'Ã¼', 'ü')
WHERE location LIKE '%Ã¼%';

#Remove periods from countries
SELECT DISTINCT country, TRIM(TRAILING "." FROM country)
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING "." FROM country)
WHERE country LIKE "United States%";

#Make the date column easier to read and change data type to `date`
SELECT `date`,
STR_TO_DATE(`date`, "%m/%d/%Y")
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, "%m/%d/%Y");

ALTER TABLE layoffs_staging2
MODIFY COLUMN percentage_laid_off DECIMAL(5,2);

-- 3. Null Values or blank values

#Check rows that have null values
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL 
OR industry = "";

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = "";

SELECT *
FROM layoffs_staging2
WHERE company = "Airbnb";

#Update rows that are the same company but had null values in industry
SELECT * 
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- Assumption: industry is a company-level attribute (not location-specific),
-- so it's safe to backfill NULLs using any other row from the same company.
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- 4. Remove Any Columns or Rows

-- These rows have no total_laid_off AND no percentage_laid_off,
-- meaning there's no way to measure layoff magnitude — unusable for analysis, so dropped.

#Remove rows that had null values 
DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

# Remove the column row_num since we are done cleaning the date
ALTER TABLE layoffs_staging2 
DROP COLUMN row_num;

#Cleaned dataset 
SELECT *
FROM layoffs_staging2;

-- Validation: confirm how many rows were removed during cleaning
SELECT COUNT(*) AS original_count FROM layoffs;
SELECT COUNT(*) AS cleaned_count FROM layoffs_staging2;

SELECT company, SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC
LIMIT 5;