SELECT * FROM parks_and_recreation.layoffs;

CREATE TABLE world_layoffs.layoffs 
LIKE parks_and_recreation.layoffs;

INSERT world_layoffs.layoffs
SELECT * FROM parks_and_recreation.layoffs;

CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

Insert world_layoffs.layoffs_staging 
SELECT * FROM world_layoffs.layoffs;

-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways


-- 1. Remove Duplicates
# First select all data and then let's check for duplicates

SELECT * FROM 
	(SELECT company, location, country, industry, total_laid_off,`date`, percentage_laid_off, stage, funds_raised_millions,
				ROW_NUMBER() OVER (
					PARTITION BY company, location, country, industry, total_laid_off,`date`, percentage_laid_off, stage, funds_raised_millions) AS row_num
			FROM 
				world_layoffs.layoffs_staging
      ) duplicates  
      where row_num>1;
      
-- one solution, which I think is a good one. Is to create a new column and add those row numbers in. Then delete where row numbers are over 2, then delete that column
ALTER TABLE world_layoffs.layoffs_staging ADD row_num INT;

create table world_layoffs.layoffs_staging2
like world_layoffs.layoffs_staging;

INSERT INTO world_layoffs.layoffs_staging2
SELECT company, location, industry, total_laid_off, percentage_laid_off,`date`, stage, country, funds_raised_millions,
	ROW_NUMBER() OVER (
					PARTITION BY company, location, industry, total_laid_off, percentage_laid_off,`date`, stage, country, funds_raised_millions) AS row_num
			FROM 
				world_layoffs.layoffs_staging;
                
-- now that we have this we can delete rows were row_num is greater than 2
DELETE FROM world_layoffs.layoffs_staging2
WHERE row_num >=2;


-- 2. Standardize Data

-- if we look at industry it looks like we have some null and empty rows, but similar data have industry value so the idea is to try and populate the field.

SELECT * FROM world_layoffs.layoffs_staging2
	ORDER BY industry;

UPDATE world_layoffs.layoffs_staging2
	SET industry = NULL
	WHERE industry ='';
    
SELECT * FROM world_layoffs.layoffs_staging2 
	WHERE company LIKE 'bally%';
-- nothing's up here.

SELECT * FROM world_layoffs.layoffs_staging2
	WHERE company LIKE 'airbnb%';
-- it looks like airbnb is a travel, but this one just isn't populated.
-- To make sure that others with similar issue are resolve as well, What we can do is
-- write a query that if there is another row with the same company name, it will update it to the non-null industry values
-- makes it easy so if there were thousands of records, we wouldn't have to manually check them all    
    
UPDATE world_layoffs.layoffs_staging2 t1
	JOIN world_layoffs.layoffs_staging2 t2
	ON t1.company = t2.company
	SET t1.industry = t2.industry
	WHERE t1.industry IS NULL
	AND t2.industry IS NOT NULL;
    
-- I also noticed the Crypto has multiple different variations. We need to standardize that so that in the event we are looking to merge or identify industry, they wont be inconsistency 

SELECT distinct industry from world_layoffs.layoffs_staging2
	ORDER BY industry;

-- let's set all to Crypto

UPDATE world_layoffs.layoffs_staging2
	SET industry = 'Crypto'
    WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

SELECT * FROM world_layoffs.layoffs_staging2
	ORDER BY country;
    
SELECT distinct country from world_layoffs.layoffs_staging2
	ORDER BY country;
    
-- everything looks good except apparently we have some "United States" and some "United States." with a period at the end. Let's standardize this.

UPDATE world_layoffs.layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

SELECT * FROM world_layoffs.layoffs_staging2;

-- Lets also fix the date column
-- we can use str to date to update this field
UPDATE world_layoffs.layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- now we can convert the data type properly
ALTER TABLE world_layoffs.layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT * FROM world_layoffs.layoffs_staging2;

-- delete data we don't need
ALTER TABLE world_layoffs.layoffs_staging2
DROP COLUMN row_num;

DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

TRUNCATE TABLE world_layoffs.layoffs_staging;

ALTER TABLE world_layoffs.layoffs_staging
DROP COLUMN row_num;
INSERT INTO world_layoffs.layoffs_staging
SELECT * FROM world_layoffs.layoffs_staging2;