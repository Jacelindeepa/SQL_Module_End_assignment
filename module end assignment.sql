# assignment module end

create database digital_course;
use digital_course;

create table learners(
	learner_id int primary key,
    full_name varchar(50),
    country varchar(50)
);

insert into learners
(learner_id,full_name,country)
values
(101, 'Raju', 'India'),
(102, 'Priya', 'USA'),
(103, 'Arun', 'UK'),
(104, 'Divya', 'India'),
(105, 'Karthik', 'Canada');


create table courses (
	course_id int primary key,
    course_name varchar(50),
    category varchar(50),
    unit_price int
    );
    
INSERT INTO courses 
(course_id, course_name, category, unit_price)
VALUES
(201, 'SQL Basics', 'Database', 2500),
(202, 'Python Programming', 'Programming', 4000),
(203, 'Power BI', 'Analytics', 3500),
(204, 'Advanced Excel', 'Analytics', 2000),
(205, 'Web Development', 'Development', 5000);

create table purchases(
	purchase_id int primary key,
    learner_id int,
    course_id int,
    FOREIGN KEY (learner_id)
    REFERENCES learners(learner_id),
    FOREIGN KEY (course_id)
    REFERENCES courses(course_id),
    quantity int,
    purchase_date date
    );
    
    INSERT INTO purchases
(purchase_id, learner_id, course_id, quantity, purchase_date)
VALUES
(1001, 101, 201, 1, '2026-01-05'),
(1002, 102, 202, 1, '2026-01-08'),
(1003, 103, 203, 2, '2026-01-10'),
(1004, 101, 204, 1, '2026-01-12'),
(1005, 104, 205, 1, '2026-01-15'),
(1006, 105, 201, 2, '2026-01-18'),
(1007, 102, 203, 1, '2026-01-20'),
(1008, 103, 205, 1, '2026-01-22');

-- joins
-- left join
select
	l.full_name as learners,
    c.course_name as course,
    p.purchase_date as Purchase_data,
    c.category as category,
    p.quantity as quanity,
    p.purchase_date as purchase_date,
    Format(c.unit_price* p.quantity,2) as total_price
    from purchases p
left join learners l
    on l.learner_id = p.learner_id
left join courses c
    on c.course_id = p.course_id
    order by total_price desc;
    
-- right join
select
	l.full_name as learners,
    c.course_name as course,
    p.purchase_date as Purchase_data,
    c.category as category,
    p.quantity as quanity,
    p.purchase_date as purchase_date,
    Format(c.unit_price* p.quantity,2) as total_price
    from purchases p
right join learners l
    on l.learner_id = p.learner_id
right join courses c
    on c.course_id = p.course_id
    order by total_price desc;
    
    
  -- inner join  
select
	l.full_name as learners,
    c.course_name as course,
    p.purchase_date as Purchase_data,
    c.category as category,
    p.quantity as quanity,
    p.purchase_date as purchase_date,
    Format(c.unit_price* p.quantity,2) as total_price
    from purchases p
inner join learners l
    on l.learner_id = p.learner_id
inner join courses c
    on c.course_id = p.course_id
    order by total_price desc;
    
    
    
    -- Q 1
    
    SELECT
    l.full_name AS learner_name,
    l.country AS country,
    FORMAT(SUM(c.unit_price * p.quantity), 2) AS total_spending
FROM purchases p
INNER JOIN learners l
    ON l.learner_id = p.learner_id
INNER JOIN courses c
    ON c.course_id = p.course_id
GROUP BY
    l.full_name,
    l.country
ORDER BY SUM(c.unit_price * p.quantity) DESC;

-- Q 2

    SELECT
    c.course_name AS course,
    SUM(p.quantity) AS total_quantity
FROM purchases p
INNER JOIN courses c
    ON c.course_id = p.course_id
GROUP BY
    c.course_id,
    c.course_name
ORDER BY total_quantity DESC
LIMIT 3;

-- Q3
Select * from courses;
select * from purchases;
select * from learners;
#q3
SELECT
    c.category AS course_category,
    FORMAT(SUM(c.unit_price * p.quantity), 2) AS total_revenue
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY SUM(c.unit_price * p.quantity) DESC;

#q4
 select c.category, 
 count(distinct l.learner_id) as unique_learner
 from courses c
 inner join purchases p
 on c.course_id = p.course_id
 inner join learners l
 on l.learner_id = p.learner_id
 group by c.category;
 
 
 #•	Q4: List learners who purchased from more than one category.
select
    l.full_name AS learner_name,
    COUNT(DISTINCT c.category) AS total_categories
from learners l
inner join purchases p
    ON l.learner_id = p.learner_id
inner join courses c
    ON p.course_id = c.course_id
group by
    l.full_name
having COUNT(DISTINCT c.category) > 1;

# Q5 Identify courses never purchased.
SELECT
    c.course_id,
    c.course_name,
    c.category
FROM courses c
LEFT JOIN purchases p
    ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL;

# q6 Find learners whose total spending is above the average learner spending.

select l.learner_id, l.full_name,
       SUM(c.unit_price * p.quantity) AS total_spending
FROM learners l
inner join purchases p ON l.learner_id = p.learner_id
inner join courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name
HAVING total_spending > (
    SELECT AVG(total)
    FROM (
        SELECT SUM(c.unit_price * p.quantity) AS total
        FROM purchases p
        JOIN courses c ON p.course_id = c.course_id
        GROUP BY p.learner_id
    ) AS avg_spending
);

SELECT course_id, course_name, unit_price
FROM courses
WHERE unit_price > ANY (
    SELECT unit_price
    FROM courses
    WHERE category = 'Analytics'
);

SELECT l.learner_id, l.full_name, l.country,
       SUM(c.unit_price * p.quantity) AS total_spending
FROM learners l
JOIN purchases p ON l.learner_id = p.learner_id
JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country
HAVING total_spending > (
    SELECT AVG(spending)
    FROM (
        SELECT SUM(c2.unit_price * p2.quantity) AS spending
        FROM learners l2
        JOIN purchases p2 ON l2.learner_id = p2.learner_id
        JOIN courses c2 ON p2.course_id = c2.course_id
        WHERE l2.country = l.country
        GROUP BY l2.learner_id
    ) AS country_avg
);


#Q9
WITH learner_spending AS (
    SELECT l.learner_id, l.full_name,
           SUM(c.unit_price * p.quantity) AS total_spending
    FROM learners l
    JOIN purchases p ON l.learner_id = p.learner_id
    JOIN courses c ON p.course_id = c.course_id
    GROUP BY l.learner_id, l.full_name
)
SELECT *
FROM learner_spending
WHERE total_spending > 10000;

#Q10 
SELECT
    l.learner_id,
    l.full_name,
    SUM(c.unit_price * p.quantity) AS total_spending,
    CASE
        WHEN SUM(c.unit_price * p.quantity) > 15000
            THEN 'High Value'
        WHEN SUM(c.unit_price * p.quantity) >= 8000
            THEN 'Medium Value'
        ELSE 'Low Value'
    END AS spending_category
FROM learners l
JOIN purchases p ON l.learner_id = p.learner_id
JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name;


#Q11
SELECT
    c.course_id,
    c.course_name,
    COALESCE(COUNT(p.purchase_id), 0) AS purchase_count
FROM courses c
LEFT JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name;

#q12
CREATE VIEW category_performance_view AS
SELECT
    c.category,
    SUM(c.unit_price * p.quantity) AS total_revenue,
    COUNT(p.purchase_id) AS number_of_purchases,
    AVG(c.unit_price * p.quantity) AS avg_revenue_per_purchase
FROM courses c
INNER JOIN purchases p
    ON c.course_id = p.course_id
GROUP BY c.category;

select * from category_performance_view;










    
    
    
    


    
    
    