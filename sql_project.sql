create database Data_analysis_proj

select * from order_data

select count(*) from order_data

select * from Delivery_Partner

select count(*) from Delivery_Partner

select * from Payment_Details

select count(*) from Payment_Details

-- vw_Order_Details	Complete order information with delivery and payment details

create view vw2_Order_Details as
select od.ID, Delivery_person_ID,Order_Date, Time_Orderd, round(Order_Total_INR,2) as Total_amount
from order_data od 
join Payment_Details pd on od.ID=pd.ID

select * from vw2_Order_Details

-- vw2_Delivery_Partner	Delivery partner profile with their order information

create view vw2_Delivery_Partner as
select dp.Delivery_person_ID,dp.Partner_Name,dp.Vehicle_Registration,dp.Monthly_Incentive_INR,
od.Type_of_vehicle, od.Time_taken_min
from Delivery_Partner dp join 
order_data od on dp.Delivery_person_ID=od.Delivery_person_ID

select * from vw2_Delivery_Partner


--- vw_Payment_Details	Order payment and transaction information

create view vw2_Payment_Details as
select od.ID, order_date, left(Time_Orderd,5) as Time, round(Item_Total_INR,2) as Item_total,pd.Delivery_Fee_INR,pd.Discount_INR,
 round(Order_Total_INR,2) as order_total, pd.Payment_Method, pd.Payment_Status
from Payment_Details pd 
join order_data od on pd.ID = od.ID

select * from vw2_Payment_Details

--- vw2_City_Operations	City, traffic, weather and delivery performance

create view vw2_City_Operations as
select ID, Delivery_person_ID, Order_Date, Time_Orderd, Weather_conditions, Road_traffic_density,City,
Time_taken_min
from order_data

select * from vw2_City_Operations

-- Find the total number of orders available in the dataset.

select COUNT(*) total_order from order_data


-- Find all orders where delivery time exceeded 45 minutes.	

select * from order_data
where Time_taken_min>45

-- Display the top 10 highest-rated delivery partners.	

select top 10 Partner_Name,Delivery_person_Ratings from order_data od join
Delivery_Partner dp on od.Delivery_person_ID = dp.Delivery_person_ID
order by Delivery_person_Ratings desc

-- Find the number of orders for each type of vehicle.

select Type_of_vehicle, COUNT(*) as [No. of order] from order_data
group by Type_of_vehicle

-- Find the total revenue, total discounts and total tips collected. 

select SUM(order_total_inr) as total_revenue, sum(discount_inr) as total_discounts,
sum(tip_inr) as total_tips from order_data od join
Payment_Details pd on od.ID = pd.ID

-- Find the average delivery time for each city.

select City, AVG(time_taken_min) from order_data
where City is not null
group by City

-- Find how many orders were paid using each payment method.

select Payment_Method, count(*) from Payment_Details
group by Payment_Method

-- Find delivery partners who have received ratings below 4.0.	

select * from order_data
where Delivery_person_Ratings<4

-- Find cities having more than 1,000 orders.

select City, COUNT(*) from order_data
group by City
having COUNT(*)>1000

-- Calculate total order value for each payment method.	

select Payment_Method, round(SUM(order_total_inr),0) as total_revenue from Payment_Details
group by Payment_Method

-- Display delivery partner names along with their employment types and total orders.

select Partner_Name, Employment_Type, COUNT(*) total_orders from order_data od 
join Delivery_Partner dp on od.Delivery_person_ID = dp.Delivery_person_ID
group by Partner_Name, Employment_Type

-- Find the average delivery time under different traffic conditions.	

select Road_traffic_density, AVG(time_taken_min) from order_data
where Road_traffic_density is not null
group by Road_traffic_density

-- Categorize delivery partners based on ratings: Excellent (4.5+), Good (4–4.49), Average (3.5–3.99), Needs Improvement (below 3.5).

with CTE AS(
select Delivery_person_ID, round(AVG(Delivery_person_Ratings),2) as Avg_rating from order_data
group by Delivery_person_ID
)
select * ,
case when avg_rating>=4.5 then 'Excellent'
	 when avg_rating>=4 then 'Good'
	 when avg_rating>=3.5 then 'Average'
else 'Need improvement' end as Rating
from cte

-- Identify payment methods where total successful transaction value exceeds ₹1,00,000.		

select Payment_Method, round(SUM(order_total_inr),0) as total_revenue from Payment_Details
where Payment_Status = 'Success'
group by Payment_Method
having SUM(order_total_inr)>100000

-- Find delivery partners whose total orders are greater than the average orders per delivery partner.

select Partner_Name, COUNT(*) as total_order from order_data od
join Delivery_Partner dp on od.Delivery_person_ID = dp.Delivery_person_ID
group by Partner_Name
having COUNT(*)>(select count(*)/count(distinct Delivery_person_ID) from order_data)
