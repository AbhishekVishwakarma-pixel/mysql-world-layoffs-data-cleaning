-- Exploratory Data Analysis (EDA)
-- Project: World Layoffs

USE world_layoffs;


-- 1. Finding the maximum layoffs and highest layoff percentage

SELECT
    MAX(total_laid_off),
    MAX(percentage_laid_off)
FROM layoffs_staging2;


-- 2. Companies that laid off 100% of their employees

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;


-- 3. Total layoffs by each company

SELECT
    company,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;


-- 4. Finding the date range of the layoffs

SELECT
    MIN(`date`),
    MAX(`date`)
FROM layoffs_staging2;


-- 5. Total layoffs by country

SELECT
    country,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;


-- 6. Total layoffs by company stage

SELECT
    stage,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;


-- 7. Monthly layoffs and rolling total

WITH Rolling_Total AS (
    SELECT
        SUBSTRING(`date`, 1, 7) AS `Month`,
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
    GROUP BY 1
)
SELECT
    `Month`,
    total_off,
    SUM(total_off) OVER(ORDER BY `Month`) AS rolling_total
FROM Rolling_Total
ORDER BY `Month`;


-- 8. Top 5 companies with the highest layoffs each year

WITH Company_Year AS (
    SELECT
        company,
        YEAR(`date`) AS years,
        SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
),

Company_Year_Rank AS (
    SELECT *,
        DENSE_RANK() OVER(
            PARTITION BY years
            ORDER BY total_laid_off DESC
        ) AS Ranking
    FROM Company_Year
    WHERE years IS NOT NULL
)

SELECT *
FROM Company_Year_Rank
WHERE Ranking <= 5
ORDER BY years, Ranking;
