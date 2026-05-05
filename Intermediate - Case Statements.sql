-- Case Statements
-- A Case Statement allows you to add logic to your Select Statement, sort of like an if else statement in other programming languages or even things like Excel

SELECT first_name, last_name, 
CASE
	WHEN age <= 30 THEN 'Young'
END
FROM parks_and_recreation.employee_demographics;


SELECT first_name, last_name, 
CASE
	WHEN age <= 30 THEN 'Young'
    WHEN age BETWEEN 31 AND 50 THEN 'Old'
    WHEN age >= 50 THEN "On Death's Door"
END
FROM parks_and_recreation.employee_demographics;

-- Now we don't just have to do simple labels like we did, we can also perform calculations
-- Let's look at giving bonuses to employees

SELECT * FROM parks_and_recreation.parks_departments;
-- The Council sent out a memo of their bonus and pay increase structure so we need to follow it
-- Basically if they make less than 45k then they get a 5% raise - very generous
-- if they make more than 45k they get a 7% raise
-- they get a bonus of 10% if they work for the Finance Department

SELECT * FROM parks_and_recreation.employee_salary join parks_and_recreation.parks_departments on dept_id=department_id;

SELECT first_name, last_name, salary, dept_id,
CASE
	WHEN salary > 45000 THEN salary + (salary * 0.05)
    WHEN salary < 45000 THEN salary + (salary * 0.07)
END AS new_salary
FROM employee_salary;

-- Now we need to also account for Bonuses, let's make a new column
SELECT first_name, last_name, salary,
CASE
	WHEN salary > 45000 THEN salary + (salary * 0.05)
    WHEN salary < 45000 THEN salary + (salary * 0.07)
END AS new_salary,
CASE
	WHEN dept_id = 6 THEN salary * .10
END AS Bonus
FROM parks_and_recreation.employee_salary;
-- as you can see Ben is the only one who get's a bonus being he is d only in finanace.

-- Join 
-- this is a amulti join table
SELECT * FROM parks_and_recreation.employee_demographics dem INNER JOIN parks_and_recreation.employee_salary sal ON dem.employee_id = sal.employee_id
JOIN parks_and_recreation.parks_departments dept
	ON dept.department_id = sal.dept_id;












































