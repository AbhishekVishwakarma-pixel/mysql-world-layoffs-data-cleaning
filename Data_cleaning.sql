# World Layoffs Dataset – Data Cleaning Using MySQL

-- =====================================================
-- PROJECT: WORLD LAYOFFS DATA CLEANING
-- TOOL: MYSQL
-- DATABASE: world_layoffs
-- =====================================================

USE world_layoffs;

-- =====================================================
-- 1. CREATE AND PREPARE STAGING TABLE
-- =====================================================

-- Create a staging table to preserve the original raw data.

CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;


-- =====================================================
-- 2. IDENTIFY DUPLICATE RECORDS
-- =====================================================

-- Assign row numbers to identify duplicate records.

WITH duplicate_cte AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                `date`,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
)

SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- =====================================================
-- 3. CREATE SECOND STAGING TABLE
-- =====================================================

-- Create another staging table with an additional row_num column.

CREATE TABLE layoffs_staging2 (
    company TEXT,
    location TEXT,
    industry TEXT,
    total_laid_off INT DEFAULT NULL,
    percentage_laid_off TEXT,
    `date` TEXT,
    stage TEXT,
    country TEXT,
    funds_raised_millions INT DEFAULT NULL,
    row_num INT
);

-- Insert data along with row numbers.

INSERT INTO layoffs_staging2
SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY
            company,
            location,
            industry,
            total_laid_off,
            percentage_laid_off,
            `date`,
            stage,
            country,
            funds_raised_millions
    ) AS row_num
FROM layoffs_staging;


-- =====================================================
-- 4. REMOVE DUPLICATE RECORDS
-- =====================================================

SET SQL_SAFE_UPDATES = 0;

-- Delete duplicate records while retaining the first occurrence.

DELETE FROM layoffs_staging2
WHERE row_num > 1;

-- Verify duplicate removal.

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;


-- =====================================================
-- 5. STANDARDIZE DATA
-- =====================================================

-- 5.1 Remove unnecessary spaces from company names.

SELECT DISTINCT TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);


-- 5.2 Identify inconsistent industry names.

SELECT DISTINCT industry
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';

-- Standardize cryptocurrency industry names.

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto %';


-- 5.3 Standardize country names by removing trailing periods.

SELECT DISTINCT
    country,
    TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);


-- 5.4 Convert date values into proper DATE format.

-- First, inspect the date conversion.

SELECT
    `date`,
    STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoffs_staging2;

-- Convert the column to DATE datatype.

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');


-- =====================================================
-- 6. HANDLE NULL AND MISSING VALUES
-- =====================================================

-- 6.1 Identify records with missing layoff information.

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;


-- 6.2 Identify missing industry values.

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
OR industry = '';


-- 6.3 Convert empty industry strings into NULL.

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';


-- 6.4 Identify records with missing industry values
-- that can potentially be populated using other records
-- belonging to the same company.

SELECT
    t1.industry,
    t2.industry
FROM layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
    ON t1.company = t2.company
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;


-- 6.5 Populate missing industry values using self join.

UPDATE layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;


-- =====================================================
-- 7. REMOVE UNNECESSARY ROWS
-- =====================================================

-- Remove records where both layoff information columns
-- are missing.

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE FROM layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;


-- =====================================================
-- 8. FINAL CLEANUP
-- =====================================================

-- Remove the temporary row number column.

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;


-- =====================================================
-- 9. FINAL DATA VERIFICATION
-- =====================================================

-- View the final cleaned dataset.

SELECT *
FROM layoffs_staging2;

-- Check remaining missing layoff values.

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL;

-- Check final industry values.

SELECT DISTINCT industry
FROM layoffs_staging2;

-- Check final country values.

SELECT DISTINCT country
FROM layoffs_staging2;

-- Check total cleaned records.

SELECT COUNT(*)
FROM layoffs_staging2;