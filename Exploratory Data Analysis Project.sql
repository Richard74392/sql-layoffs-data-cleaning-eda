-- Exploratory Data Analysis

SELECT *
FROM layoffs_staging2;

#Check MAX total_laid_off and percentage_laid_off
SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_staging2;

#Check biggest companies that laid off everyone 
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER By total_laid_off DESC;

#Check companies with the largest funds that laid off everyone
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER By funds_raised_millions DESC;

#Companies that laid off the most amount of people
SELECT company, SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;

#Check the earliest and latest layoffs in the dataset 
SELECT MIN(`date`), MAX(`date`)
FROM layoffs_staging2;

#The industry with most amount of layoffs
SELECT industry, SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;

#The country with most amount of layoffs
SELECT country, SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

#Number of people layed off per year
SELECT YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

#Stage of the companies when layed off people
SELECT stage, SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;

#Total number of people laid off per month
SELECT DATE_FORMAT(`date`, '%Y-%m') AS `MONTH`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE DATE_FORMAT(`date`, '%Y-%m') IS NOT NULL
GROUP BY `MONTH` 
ORDER BY 1 ASC;

#Rolling total of number of people laid off per month
WITH Rolling_total AS 
(
SELECT DATE_FORMAT(`date`, '%Y-%m') AS `MONTH`, SUM(total_laid_off) AS sum_of_total_laid_off
FROM layoffs_staging2
WHERE DATE_FORMAT(`date`, '%Y-%m') IS NOT NULL
GROUP BY `MONTH` 
ORDER BY 1 ASC
)
SELECT `MONTH`, sum_of_total_laid_off, SUM(sum_of_total_laid_off) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_total;

#Which company and year that companies laid off the most people
SELECT company, YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;

#Largest layoffs of top 5 companies each year
WITH company_year (company, years, total_laid_off) AS
( #CTE 1: Which company and year that companies laid off the most people
SELECT company, YEAR(`date`), SUM(total_laid_off) 
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
), Company_Year_Rank AS
( #CTE 2: Gave each company a rank based on total laid off people per year
SELECT *, DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM company_year
WHERE years IS NOT NULL
) #Filtered for the top 5 companies with the largest layoffs each year
SELECT * 
FROM Company_Year_Rank
WHERE Ranking <= 5;

#Layoffs relative to funding raised — flags well-funded companies that still cut deep
SELECT company, total_laid_off, funds_raised_millions,
ROUND(total_laid_off / funds_raised_millions, 2) AS layoffs_per_million
FROM layoffs_staging2
WHERE funds_raised_millions > 0
ORDER BY layoffs_per_million DESC
LIMIT 10;

#Average layoff percentage by company stage
SELECT stage, ROUND(AVG(percentage_laid_off),2) AS avg_pct_laid_off
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL
GROUP BY stage
ORDER BY avg_pct_laid_off DESC;

#3-month moving average of total layoffs
WITH monthly AS (
SELECT DATE_FORMAT(`date`,'%Y-%m') AS `month`, SUM(total_laid_off) AS total
FROM layoffs_staging2
GROUP BY `month`
)
SELECT `month`, total,
ROUND(AVG(total) OVER (ORDER BY `month` ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),0) AS moving_avg_3mo
FROM monthly
ORDER BY `month`;


