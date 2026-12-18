# World Layoffs Data Cleaning Using MySQL

📌 Project Overview

This project focuses on cleaning and preparing a real-world World Layoffs dataset using MySQL.

The dataset contains information about layoffs across different companies, industries, countries, and time periods.

The primary objective was to identify and handle duplicate records, standardize inconsistent data, manage missing values, and prepare the dataset for further analysis.

🛠️ Tools & Technologies

- Database: MySQL
- IDE: MySQL Workbench
- Language: SQL
- Dataset: World Layoffs Dataset

 📂 Dataset Information

The dataset contains the following columns:

| Column                | Description |

| company               | Name of the company |
| location              | Company location |
| industry              | Industry of the company |
| total_laid_off        | Total employees laid off |
| percentage_laid_off   | Percentage of workforce laid off |
| date                  | Date of layoffs |
| stage                 | Funding stage of the company |
| country               | Country where layoffs occurred |
| funds_raised_millions | Funds raised by the company in millions |

🔍 Data Cleaning Process

1. Creating Staging Tables
- Created staging tables to preserve the original raw dataset.
- Copied the original data into staging tables.
- Used a separate staging table for duplicate identification and removal.

2. Removing Duplicate Records
- Used `ROW_NUMBER()` window function to identify duplicate records.
- Partitioned records based on all relevant dataset columns.
- Removed duplicate records while retaining one occurrence of each duplicate group.

3. Standardizing Data
- Used `TRIM()` to remove unwanted spaces from company names.
- Standardized inconsistent industry names such as Crypto-related categories.
- Removed trailing periods from country names.
- Converted date values from text format into the proper `DATE` datatype.

4. Handling NULL Values
- Identified missing and empty industry values.
- Converted empty industry strings into `NULL`.
- Used a self join to populate missing industry values using matching company records.

5. Removing Unnecessary Records
- Identified records where both `total_laid_off` and `percentage_laid_off` were NULL.
- Removed records that did not contain either of these layoff details.

6. Final Data Validation
- Removed the temporary `row_num` column.
- Checked the cleaned dataset.
- Verified distinct industry and country values.
- Reviewed remaining NULL values.

💡 SQL Concepts Used

This project provided practical experience with:

- SELECT, UPDATE, DELETE
- CREATE TABLE and INSERT INTO
- Common Table Expressions (CTEs)
- Window Functions (`ROW_NUMBER()`)
- Self Joins
- String Functions (`TRIM()`)
- Date Functions (`STR_TO_DATE()`)
- NULL Handling
- ALTER TABLE
- DISTINCT and WHERE clauses

📈 Key Learnings

- Understanding how to work with real-world raw datasets.
- Learning why staging tables are important during data cleaning.
- Applying window functions to identify duplicate records.
- Using self joins to populate missing information.
- Understanding data standardization and NULL handling.
- Improving SQL problem-solving skills through practical implementation.

📁 Project Files

- `data_cleaning.sql` – Contains the SQL queries used for data cleaning.
- `layoffs.csv` – Original dataset (if included).

🚀 Conclusion

This project helped me gain hands-on experience in SQL-based data cleaning and understand the importance of data quality before performing exploratory data analysis.

I look forward to applying these skills to more real-world data analytics projects.

---

**Author:** Abhishek Vishwakarma

**GitHub:** https://github.com/AbhishekVishwakarma-pixel
