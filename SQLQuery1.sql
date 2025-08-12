drop table if exists goldusers_signup;
CREATE TABLE goldusers_signup(userid integer,gold_signup_date date); 

INSERT INTO goldusers_signup(userid,gold_signup_date) 
 VALUES (1,'09-22-2017'),
(3,'04-21-2017');

drop table if exists users;
CREATE TABLE users(userid integer,signup_date date); 

INSERT INTO users(userid,signup_date) 
 VALUES (1,'09-02-2014'),
(2,'01-15-2015'),
(3,'04-11-2014');

drop table if exists sales;
CREATE TABLE sales(userid integer,created_date date,product_id integer); 

INSERT INTO sales(userid,created_date,product_id) 
 VALUES (1,'04-19-2017',2),
(3,'12-18-2019',1),
(2,'07-20-2020',3),
(1,'10-23-2019',2),
(1,'03-19-2018',3),
(3,'12-20-2016',2),
(1,'11-09-2016',1),
(1,'05-20-2016',3),
(2,'09-24-2017',1),
(1,'03-11-2017',2),
(1,'03-11-2016',1),
(3,'11-10-2016',1),
(3,'12-07-2017',2),
(3,'12-15-2016',2),
(2,'11-08-2017',2),
(2,'09-10-2018',3);


drop table if exists product;
CREATE TABLE product(product_id integer,product_name text,price integer); 

INSERT INTO product(product_id,product_name,price) 
 VALUES
(1,'p1',980),
(2,'p2',870),
(3,'p3',330);


select * from sales;
select * from product;
select * from goldusers_signup;
select * from users;

select
sales.userid,
sum(product.price) as total_price
from product
inner join sales
on product.product_id = sales.product_id
group by userid;
-- how many days each customer visited zomato
select
userid,
count(distinct created_date) as each_customer_come_at_how_namy_dates
from sales
group by userid

-- what was the first product purchesed by each of the customer
select*from(
select
	*,
	rank() over (partition by userid order by created_date) as rnk
from sales) a where rnk=1;
--1. what is the most purcheshed item in the manue and how many times it is purchesd by all customer 2. and who are those customer who puchesed that product
--1.
select top 1
	product_id,
	 count(product_id) as number_of_purchese
from sales
group by product_id
order by count(product_id) desc

--2.
select distinct userid,product_id from sales where product_id =
(select top 1
	product_id
from sales
group by product_id
order by count(product_id) desc)
-- this query shows product_id 2 and thosose users who purchesed this product

--3. this code shows those customer who has purcheshed the product with product_id 2 how many times
select distinct userid,count(product_id) as cnt from sales where product_id =
(select top 1
	product_id
from sales
group by product_id
order by count(product_id) desc)
group by userid;

-- which item is most popular for each of the customer
select*from
(select
*,
rank() over(partition by userid order by cnt desc) as rnk from 
(select 
userid,
product_id,
count(product_id) as cnt
from sales
group by 
userid,
product_id)a)b 
where rnk=1;

-- which item is first purchesed by customer after they became a gold member
select
b.*
from
(select 
a.*,
rank() over(partition by userid order by created_date asc) as rnk
from
(select 
sales.userid,
created_date,
product_id,
gold_signup_date
from sales
inner join goldusers_signup
on sales.userid = goldusers_signup.userid -- cosidering those users who have goldmembership
and created_date>=gold_signup_date) a)b
where rnk=1;

-- which item has been purchsed just before the customer became a member
select
b.*
from
(select
a.*,
rank() over(partition by userid order by created_date desc) as rnk
from
(select
sales.userid,
created_date,
product_id,
gold_signup_date
from sales
inner join goldusers_signup
on sales.userid = goldusers_signup.userid
and created_date<=gold_signup_date)a)b
where rnk=1;

-- what is the total order and amount spent for each member before they became a gold member 
select
c.userid,
count(created_date) as total_order,
sum(price) as total_price
from
(select
b.*,
price
from
(select
sales.userid,
created_date,
sales.product_id,
gold_signup_date
from sales 
inner join goldusers_signup
on sales.userid = goldusers_signup.userid
and created_date<=gold_signup_date) b
inner join product
on b.product_id = product.product_id)c
group by
userid

-- if buying each product generates points for eg 5rs=2 zomato point and each [product has diffrent purchesing point 
-- for example for p2 5rs=1zomato point ,for p2 10rs=5 zomato points and p3 5rs=1 zomato point and 5rs=1 zomato point
--1.calculate total points collected by each customer 2.and for which product most points  have been given till now
--1.
select
userid,
sum(total_points) as total_amount_spent_by_customer
from
(select
c.*,
total_amount/points as total_points
from
(select
b.*,
case when product_id=1 then 5 when product_id=2 then 2 when product_id=3 then 5 else 0 end as points
from
(select
a.userid,
a.product_id,
sum(price) as total_amount
from
(select 
userid,
sales.product_id,
price
from sales
inner join product
on sales.product_id = product.product_id)a
group by a.userid,
product_id)b)c)d
group by userid

--2.
select
e.*,
rank() over(order by total_amount_spent_by_customer desc)as rnk
from
(select
product_id,
sum(total_points) as total_amount_spent_by_customer
from
(select
c.*,
total_amount/points as total_points
from
(select
b.*,
case when product_id=1 then 5 when product_id=2 then 2 when product_id=3 then 5 else 0 end as points
from
(select
a.userid,
a.product_id,
sum(price) as total_amount
from
(select 
userid,
sales.product_id,
price
from sales
inner join product
on sales.product_id = product.product_id)a
group by a.userid,
product_id)b)c)d
group by product_id)e

-- In the first one year after a customer joins the gold program(including their join dates)irrespective what the customer 
-- has purchesed they earn 5 zomato points for every 10 rs spent then what was their total point earning in first one year

-- we can say that 1 zomato point = 2rs
-- 1 rs=0.5 zomato point
-- we avoide multipliaction operation as * symbol try to print the whole content of the table
select
b.*,
price*0.5 as Total_points_earned
from
(select
a.*,
product.price
from
(select
sales.userid,
created_date,
product_id,
gold_signup_date
from sales
inner join goldusers_signup
on sales.userid=goldusers_signup.userid
and created_date>=gold_signup_date
and created_date<=DATEADD(year,1,gold_signup_date))a
inner join product
on a.product_id=product.product_id)b

-- Rank all the transaction for each member whenever they are a zomato gold member and for every non gold member transaction marks as 'na'
select
b.*,
case when rnk=0 then 'na' else rnk end as rnkk
from
(select
a.*,
cast((case when gold_signup_date is NULL then 0 else  rank() over(partition by userid order by created_date desc) end ) as varchar) as rnk
from

(select
sales.userid,
product_id,
created_date,
gold_signup_date
from sales
left join goldusers_signup
on sales.userid=goldusers_signup.userid
and created_date>=gold_signup_date)a)b
