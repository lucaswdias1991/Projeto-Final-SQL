
-- =============================================
-- FINAL SQL PROJECT - TECH OF
-- 09.11.2026
-- SAMUEL, ELOISA, VALÉRIO, LUCAS
-- =============================================

use adventureworks2017
go

select
    -- order data
    h.salesorderid,
    h.orderdate,
    year(h.orderdate) as salesyear,
    month(h.orderdate) as salesmonth,
    datepart(quarter, h.orderdate) as salesquarter,
    h.customerid,

    -- product and location
    d.productid,
    p.[name] as productname,
    pc.[name] as category,
    ps.[name] as subcategory,
    t.[name] as territory,

    -- sales and discounts
    d.orderqty,
    d.unitprice,
    d.unitpricediscount,
    d.unitprice * d.orderqty as revenuebeforediscount,
    d.unitprice * d.unitpricediscount * d.orderqty as discountamount,
    d.linetotal as revenue,

    -- costs and profitability
    p.standardcost as standardcost,
    p.standardcost * d.orderqty as cost,
    d.linetotal - (p.standardcost * d.orderqty) as estimatedprofit,
    (d.linetotal - (p.standardcost * d.orderqty))
        / (d.linetotal * 1.0) * 100 as profitpercentage,

    -- sales channel
    h.onlineorderflag

into dbo.marketinganalysispanel

from sales.salesorderheader as h

join sales.salesorderdetail as d
    on h.salesorderid = d.salesorderid

join production.product as p
    on d.productid = p.productid

left join production.productsubcategory as ps
    on p.productsubcategoryid = ps.productsubcategoryid

left join production.productcategory as pc
    on ps.productcategoryid = pc.productcategoryid

join sales.salesterritory as t
    on h.territoryid = t.territoryid

go


-- display all columns and records from the data panel
select
    *
from dbo.marketinganalysispanel


-- data integrity (7 tests)

-- 1st test: total number of records
-- 121237 records in total
select
    count(*) as totalrecords
from dbo.marketinganalysispanel


-- 2nd test: null values

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where salesorderid is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where orderdate is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where productid is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where productname is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where orderqty is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where unitprice is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where totalafterdiscounts is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where standardcost is null

-- 0 null values
select
    count(*) as totalrecordsnull
from dbo.marketinganalysispanel
where totalprofit is null


-- 3rd test: duplicate records

-- no repeated combinations of sales orders and products
select
    salesorderid,
    productid,
    count(*) as totalrecords
from dbo.marketinganalysispanel
group by
    salesorderid,
    productid
having count(*) > 1


-- 4th test: date range

-- results from 31.05.2011 to 30.06.2014
select
    min(orderdate) as oldestdate,
    max(orderdate) as newestdate
from dbo.marketinganalysispanel


-- 5th test: quantities and prices

-- no negative or zero quantities
select
    orderqty,
    count(*) as totalrecords
from dbo.marketinganalysispanel
where orderqty <= 0
group by orderqty

-- no negative or zero prices
select
    unitprice,
    count(*) as totalrecords
from dbo.marketinganalysispanel
where unitprice <= 0
group by unitprice


-- 6th test: costs and profitability

-- no negative or zero standard costs
select
    standardcost,
    count(*) as totalrecords
from dbo.marketinganalysispanel
where standardcost <= 0
group by standardcost

-- 532 records with total profit equal to or below zero
select
    totalprofit,
    count(*) as totalrecords
from dbo.marketinganalysispanel
where totalprofit <= 0
group by totalprofit


-- 7th test: join integrity

-- 121317 records in the original sales order detail table
select
    count(*) as totalrecords
from sales.salesorderdetail

-- 121317 records in the data panel
select
    count(*) as totalrecords
from dbo.marketinganalysispanel


-- =============================================
-- QUESTION 1 - SEASONALITY ANALYSIS
-- =============================================

-- analysis 1: revenue seasonality

-- objective: analyze monthly revenue across different years
-- to identify seasonal patterns in sales revenue


select
    year(orderdate) as salesyear,
    month(orderdate) as salesmonth,
    sum(revenue) as totalrevenue
from dbo.marketinganalysispanel
group by
    year(orderdate),
    month(orderdate)
order by
    salesyear,
    salesmonth


-- analysis 2: monthly revenue seasonality

-- objective: analyze total revenue for each month across all years
-- to identify which months have higher or lower revenue
select
    month(orderdate) as salesmonth,
    sum(revenue) as totalrevenue
from dbo.marketinganalysispanel
group by
    month(orderdate)
order by
    salesmonth

    
-- analysis 3: average monthly revenue comparison

-- objective: compare average revenue for each month across all years
-- to identify recurring patterns in monthly revenue
select
    month(orderdate) as salesmonth,
    avg(revenue) as averagerevenue
from dbo.marketinganalysispanel
group by
    month(orderdate)
order by
    salesmonth
    

-- analysis 4: average monthly revenue by year

-- objective: compare average monthly revenue across different years
-- to identify recurring seasonal patterns
select
    year(orderdate) as salesyear,
    month(orderdate) as salesmonth,
    sum(revenue) as totalrevenue,
    avg(revenue) as averagerevenue
from dbo.marketinganalysispanel
group by
    year(orderdate),
    month(orderdate)
order by
    salesyear,
    salesmonth


-- analysis 5: quarterly revenue seasonality

-- objective: compare total revenue across quarters and years
-- to identify recurring seasonal patterns
select
    year(orderdate) as salesyear,
    datepart(quarter, orderdate) salesquarter,
    sum(revenue) as totalrevenue
from dbo.marketinganalysispanel
group by
    year(orderdate),
    datepart(quarter, orderdate)
order by    
    salesyear,
    salesquarter

-- analysis 6: year-over-year monthly revenue comparison

-- objective: compare monthly revenue between consecutive years
-- to identify increases, decreases and recurring seasonal patterns
select
    currentyear.salesyear,
    currentyear.salesmonth,
    currentyear.totalrevenue as currentrevenue,
    previousyear.totalrevenue as previousrevenue,
    currentyear.totalrevenue - previousyear.totalrevenue as revenuedifference 
from
    (
        select
            year(orderdate) as salesyear,
            month(orderdate) as salesmonth,
            sum(revenue) as totalrevenue
        from dbo.marketinganalysispanel
        group by
            year(orderdate),
            month(orderdate)
    ) as currentyear
join
    (
        select
            year(orderdate) as salesyear,
            month(orderdate) as salesmonth,
            sum(revenue) as totalrevenue
        from dbo.marketinganalysispanel
        group by
            year(orderdate),
            month(orderdate)
    ) as previousyear
    on currentyear.salesmonth = previousyear.salesmonth
    and currentyear.salesyear = previousyear.salesyear + 1
order by
    currentyear.salesyear,
    currentyear.salesmonth


-- analysis 1: profitability seasonality

-- objective: analyze monthly estimated profit across different years
-- to identify seasonal patterns in profitability
select
    year(orderdate) as salesyear,
    month(orderdate) as salesmonth,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    year(orderdate),
    month(orderdate)
order by
    salesyear,
    salesmonth


-- analysis 2: monthly estimated profit seasonality

-- objective: analyze total estimated profit for each month across all years
-- to identify which months have higher or lower estimated profit
select
    month(orderdate) as salesmonth,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    month(orderdate)
order by
    salesmonth

    
-- analysis 3: average monthly estimated profit

-- objective: analyze average estimated profit for each month across all years
-- to identify recurring patterns in monthly profitability
select
    month(orderdate) as salesmonth,
    avg(estimatedprofit) as averageestimatedprofit
from dbo.marketinganalysispanel
group by
    month(orderdate)
order by
    salesmonth
    

-- analysis 4: average monthly estimated profit by year

-- objective: compare average estimated profit for each month across different years
-- to identify recurring seasonal patterns
select
    year(orderdate) as salesyear,
    month(orderdate) as salesmonth,
    sum(estimatedprofit) as totalestimatedprofit,
    avg(estimatedprofit) as averageestimatedprofit
from dbo.marketinganalysispanel
group by
    year(orderdate),
    month(orderdate)
order by
    salesyear,
    salesmonth


-- analysis 5: quarterly profit seasonality

-- objective: compare total profit across quarters and years
-- to identify recurring seasonal patterns
select
    year(orderdate) as salesyear,
    datepart(quarter, orderdate) salesquarter,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    year(orderdate),
    datepart(quarter, orderdate)
order by    
    salesyear,
    salesquarter

-- analysis 6: year-over-year monthly profit comparison

-- objective: compare monthly estimated profit between consecutive years
-- to identify increases, decreases and recurring seasonal patterns
select
    currentyear.salesyear,
    currentyear.salesmonth,
    currentyear.totalestimatedprofit as currentestimatedprofit,
    previousyear.totalestimatedprofit as previousestimatedprofit,
    currentyear.totalestimatedprofit - previousyear.totalestimatedprofit as estimatedprofitdifference 
from
    (
        select
            year(orderdate) as salesyear,
            month(orderdate) as salesmonth,
            sum(estimatedprofit) as totalestimatedprofit
        from dbo.marketinganalysispanel
        group by
            year(orderdate),
            month(orderdate)
    ) as currentyear
join
    (
        select
            year(orderdate) as salesyear,
            month(orderdate) as salesmonth,
            sum(estimatedprofit) as totalestimatedprofit
        from dbo.marketinganalysispanel
        group by
            year(orderdate),
            month(orderdate)
    ) as previousyear
    on currentyear.salesmonth = previousyear.salesmonth
    and currentyear.salesyear = previousyear.salesyear + 1
order by
    currentyear.salesyear,
    currentyear.salesmonth


-- analysis 7: monthly profit margin trend (profit)

-- objective: analyze monthly profit margins
-- to identify improvements or reductions in profitability
select
    salesyear,
    salesmonth,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    case
        when sum(revenue) > 0
        then sum(estimatedprofit) * 100.0 / sum(revenue)
        else 0
    end as profitmarginpercentage
from dbo.marketinganalysispanel
group by
    salesyear,
    salesmonth
order by
    salesyear,
    salesmonth


-- analysis 8: discounted vs non-discounted sales (profit)

-- objective: compare sales volume, revenue and estimated profit
-- between discounted and non-discounted products
select
    case
        when unitpricediscount > 0 then 'with discount'
        else 'without discount'
    end as discounttype,
    sum(orderqty) as totalquantity,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    case
        when sum(revenue) > 0
        then sum(estimatedprofit) * 100.0 / sum(revenue)
        else 0
    end as profitmarginpercentage
from dbo.marketinganalysispanel
group by
    case
        when unitpricediscount > 0 then 'with discount'
        else 'without discount'
    end


-- analysis 9: annual revenue and profit by category

-- objective: identify which product categories
-- contribute to revenue and profit growth or decline
select
    salesyear,
    category,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    sum(orderqty) as totalquantity
from dbo.marketinganalysispanel
group by
    salesyear,
    category
order by
    category,
    salesyear


-- final analysis: total revenue and total profit

-- objective: analyze monthly total revenue, total cost,
-- total profit and average profit margin across different years
-- to provide an overall view of the company's financial performance

select 
    year(h.orderdate) as orderyear,
    month(h.orderdate) as ordermonth,
    datename(month, h.orderdate) as monthname,
    sum(d.orderqty * d.unitprice * (1.0 - d.unitpricediscount)) as totalrevenue,
    sum(d.orderqty * p.standardcost) as totalcost,
    sum(d.orderqty * d.unitprice * (1.0 - d.unitpricediscount)) - sum(d.orderqty * p.standardcost) as totalprofit,
    avg((d.unitprice * (1.0 - d.unitpricediscount)) - p.standardcost) as avgmargin
from 
    sales.salesorderheader as h
join 
    sales.salesorderdetail as d on h.salesorderid = d.salesorderid
join 
    production.product as p on d.productid = p.productid
group by 
    year(h.orderdate),
    month(h.orderdate),
    datename(month, h.orderdate)
order by 
    orderyear, 
    ordermonth


-- additional analysis 1: average discount per item

-- objective: calculate the average discount applied per item
-- to understand the company's discounting practices
select
    salesyear,
    avg(unitpricediscount) as averagediscount
from dbo.marketinganalysispanel
group by
    salesyear
order by
    salesyear


-- additional analysis 2: quantity of items purchased

-- objective: analyze the total order quantity of products sold per year
-- to identify changes in the company's sales volume over time
select
salesyear,
sum(orderqty) as totalorderqty
from dbo.marketinganalysispanel
group by
    salesyear
order by
    salesyear


-- additional analysis 3: monthly profit margin ranking

-- objective: rank months according to their profit margins
-- to identify the months with the highest and lowest profitability
select
    salesyear,
    salesmonth,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    (sum(estimatedprofit) / (sum(revenue) * 1.0)) * 100 as profitmarginpercentage,
    rank() over (
        partition by salesyear
        order by
            (sum(estimatedprofit) / (sum(revenue) * 1.0)) * 100 desc
    ) as monthlyrank
from dbo.marketinganalysispanel
group by
    salesyear,
    salesmonth
order by
    salesyear,
    salesmonth


-- additional analysis 4: quarterly profit margin ranking

-- objective: rank quarters according to their profit margins
-- to identify the quarters with the highest and lowest profitability
select
    salesyear,
    salesquarter,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    (sum(estimatedprofit) / (sum(revenue) * 1.0)) * 100 as profitmarginpercentage,
    rank() over (
        partition by salesyear
        order by
            (sum(estimatedprofit) / (sum(revenue) * 1.0)) * 100 desc
    ) as quarterrank
from dbo.marketinganalysispanel
group by
    salesyear,
    salesquarter
order by
    salesyear,
    salesquarter


-- =============================================
-- QUESTION 2 - REVENUE AND PROFITABILITY TRENDS
-- =============================================

-- analysis 1: annual revenue trend

-- objective: analyze total revenue across different years
-- to identify upward or downward trends in the company's sales
select
    salesyear,
    sum(revenue) as totalrevenue
from dbo.marketinganalysispanel
group by
    salesyear
order by
    salesyear


-- analysis 2: annual estimated profit trend

-- objective: analyze total estimated profit across different years
-- to identify upward or downward trends in the company's profitability
select
    salesyear,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    salesyear
order by
    salesyear


-- analysis 3: monthly revenue and profit trend

-- objective: analyze monthly revenue and estimated profit across different years
-- to identify upward or downward trends in sales and profitability over time
select
    salesyear,
    salesmonth,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    salesyear,
    salesmonth
order by
    salesyear,
    salesmonth


-- analysis 4: year-over-year revenue growth

-- objective: compare annual revenue between consecutive years
-- to calculate growth or decline percentages over time
select
    currentyear.salesyear,
    currentyear.totalrevenue as currentyearrevenue,
    previousyear.totalrevenue as previousyearrevenue,
    (
        (currentyear.totalrevenue - previousyear.totalrevenue)
        / (previousyear.totalrevenue * 1.0)
    ) * 100 as revenuegrowthpercentage
from
    (
        select
            salesyear,
            sum(revenue) as totalrevenue
        from dbo.marketinganalysispanel
        group by
            salesyear
    ) as currentyear
join
    (
        select
            salesyear,
            sum(revenue) as totalrevenue
        from dbo.marketinganalysispanel
        group by
            salesyear
    ) as previousyear
    on currentyear.salesyear = previousyear.salesyear + 1
order by
    currentyear.salesyear


-- analysis 5: year-over-year estimated profit growth

-- objective: compare annual estimated profit between consecutive years
-- to calculate growth or decline percentages over time
select
    currentyear.salesyear,
    currentyear.totalestimatedprofit as currentyearestimatedprofit,
    previousyear.totalestimatedprofit as previousyearestimatedprofit,
    (
        (currentyear.totalestimatedprofit - previousyear.totalestimatedprofit)
        / (previousyear.totalestimatedprofit * 1.0)
    ) * 100 as estimatedprofitgrowthpercentage
from
    (
        select
            salesyear,
            sum(estimatedprofit) as totalestimatedprofit
        from dbo.marketinganalysispanel
        group by
            salesyear
    ) as currentyear
join
    (
        select
            salesyear,
            sum(estimatedprofit) as totalestimatedprofit
        from dbo.marketinganalysispanel
        group by
            salesyear
    ) as previousyear
    on currentyear.salesyear = previousyear.salesyear + 1
order by
    currentyear.salesyear


-- analysis 6: monthly profit margin trend

-- objective: analyze monthly profit margin across different years
-- to identify improvements or declines in the company's profitability
select
    salesyear,
    salesmonth,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    (
        (sum(estimatedprofit) / (sum(revenue) * 1.0)) * 100
    ) as profitmarginpercentage
from dbo.marketinganalysispanel
group by
    salesyear,
    salesmonth
order by
    salesyear,
    salesmonth  


-- analysis 7: quarterly revenue and estimated profit trend

-- objective: analyze quarterly revenue and estimated profit across different years
-- to identify seasonal patterns and long-term changes in sales and profitability
select
    salesyear,
    salesquarter,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit
from dbo.marketinganalysispanel
group by
    salesyear,
    salesquarter
order by
    salesyear,
    salesquarter  


-- =============================================
-- QUESTION 3 - CUSTOMER VALUE AND PROFITABILITY
-- =============================================

-- analysis 1: customer profitability ranking

-- objective: identify the top 10 customers generating the highest estimated profit
-- to understand which customers contribute most to overall profitability
select top 10
    customerid,
    count(distinct salesorderid) as totalorders,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    case
        when sum(revenue) = 0 then 0
        else sum(estimatedprofit) / sum(revenue) * 100
    end as profitmargin
from dbo.marketinganalysispanel
group by customerid
order by totalestimatedprofit desc


-- analysis 2: customer revenue vs profitability

-- objective: compare total revenue and estimated profit across customers
-- to identify customers generating high revenue and strong profitability
select top 10
    customerid,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    sum(cost) as totalcost,
    sum(orderqty) as totalquantity
from dbo.marketinganalysispanel
group by customerid
order by totalrevenue desc


-- analysis 3: customer purchasing frequency

-- objective: analyze customer purchasing frequency and average revenue
-- to identify the most frequent customers and their contribution to profitability
select
    customerid,
    count(distinct salesorderid) as totalorders,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    sum(revenue) / nullif(count(distinct salesorderid), 0) as averagerevenueperorder
from dbo.marketinganalysispanel
group by customerid
order by totalorders desc


-- analysis 4: customer value segmentation

-- objective: segment customers according to their total revenue
-- to identify high-value, medium-value and low-value customers
with customervalue as (
    select
        customerid,
        sum(revenue) as totalrevenue,
        sum(estimatedprofit) as totalestimatedprofit
    from dbo.marketinganalysispanel
    group by customerid
)
select
    customerid,
    totalrevenue,
    totalestimatedprofit,
    case
        when totalrevenue >= 10000 then 'high value'
        when totalrevenue >= 5000 then 'medium value'
        else 'low value'
    end as customervaluecategory
from customervalue
order by totalrevenue desc


-- analysis 5: customer value category distribution

-- objective: calculate the number of customers in each value category
-- to understand the distribution of high-value, medium-value and low-value customers
select
    customervaluecategory,
    count(*) as totalcustomers
from (
    select
        customerid,
        case
            when sum(revenue) >= 10000 then 'high value'
            when sum(revenue) >= 5000 then 'medium value'
            else 'low value'
        end as customervaluecategory
    from dbo.marketinganalysispanel
    group by customerid
) as customervalue
group by customervaluecategory
order by totalcustomers desc


-- analysis 6: customer profitability segmentation

-- objective: classify customers according to their estimated profitability
-- to identify profitable and non-profitable customers and support management decisions
select
    case
        when totalestimatedprofit > 0 then 'profitable'
        else 'non-profitable'
    end as profitabilitycategory,
    count(*) as totalcustomers,
    sum(totalrevenue) as totalrevenue,
    sum(totalestimatedprofit) as totalestimatedprofit
from (
    select
        customerid,
        sum(revenue) as totalrevenue,
        sum(estimatedprofit) as totalestimatedprofit
    from dbo.marketinganalysispanel
    group by customerid
) as customerprofitability
group by
    case
        when totalestimatedprofit > 0 then 'profitable'
        else 'non-profitable'
    end
order by totalcustomers desc


-- =============================================
-- QUESTION 3 - Discounts Analysis
-- =============================================

-- 1.Department Overview: Average & Maximum Discounts by Category
select 
    category as ProductCategory,
    avg(UnitPriceDiscount) * 100 as AvgDiscountPercentage,
    max(UnitPriceDiscount) * 100 as MaxDiscountPercentage,
    avg(UnitPrice * UnitPriceDiscount) as AvgDiscountAmountPerUnit,
    SUM(OrderQty) AS TotalUnitsSoldUnderCategory,
    sum(OrderQty * UnitPrice * UnitPriceDiscount) as TotalDiscountValueGiven
from dbo.marketinganalysispanel
where UnitPriceDiscount > 0
group by category
order by AvgDiscountPercentage desc

-- Subcategory Breakdown: Which Niche Departments Cut Prices Most
select Top 10
    category as MainCategory,
    subcategory as SubCategory,
    avg(UnitPriceDiscount) * 100 as AvgDiscountPercentage,
    max(UnitPriceDiscount) * 100 as MaxDiscountPercentage,
    sum(OrderQty) as TotalUnitsSoldUnderCategory
from dbo.marketinganalysispanel
where UnitPriceDiscount > 0 
group by category, subcategory
order by AvgDiscountPercentage desc

-- Top 10 items with the lower discount by subcategory
select top 10 
    productid,
    subcategory as ProductName,
    min(UnitPriceDiscount) as MinDiscountPercentage,
    min(UnitPrice * UnitPriceDiscount) as MinDiscountAmountPerUnit
from dbo.marketinganalysispanel
where UnitPriceDiscount > 0
group by productid, subcategory
order by MinDiscountPercentage asc

-- Average unit price per category
select 
    category as ProductCategory,
    avg(UnitPrice) as AvgUnitPrice
from dbo.marketinganalysispanel
group by category
order by AvgUnitPrice desc

-- Average discount applied per item: active discount
select
    salesyear,
    avg(UnitPrice * UnitPriceDiscount) as average_discount_amount_per_item
from dbo.marketinganalysispanel
where UnitPriceDiscount > 0
group by
    salesyear
order by
    salesyear

-- =============================================
-- QUESTION 3 - PRODUCT PROFITABILITY 
-- =============================================

-- analysis 1: product profitability analysis

-- objective: analyse revenue, estimated profit and profit margins by product category and subcategory
-- to identify the most and least profitable product groups and support product management decisions
select  
    category,
    subcategory,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    sum(orderqty) as totalorderqty,
    cast(
        case 
            when sum(revenue) > 0 
            then round((sum(estimatedprofit) * 100.0 / sum(revenue)), 1) 
            else 0 
        end 
    as decimal(5,1)) as profitmarginpercentage
from dbo.marketinganalysispanel
group by 
    category, 
    subcategory
order by 
    totalestimatedprofit desc


-- analysis 2: impact of discounts on product profitability

-- objective: analyse the relationship between average discounts and estimated profitability across selected products
-- to identify products with high discount levels and negative estimated profitability, supporting pricing and discount management decisions
select  
    category,
    subcategory,
    productname,
    count(salesorderid) as totaltransactions,
    sum(orderqty) as totalqtysold,
    avg(unitpricediscount) as averagediscount,
    sum(revenue) as totalrevenue,
    sum(estimatedprofit) as totalestimatedprofit,
    avg(profitpercentage) as avgprofitpercentage
from dbo.marketinganalysispanel
where subcategory in ('caps', 'jerseys', 'road frames')
group by 
    category,
    subcategory,
    productname
order by 
    averagediscount desc


-- =============================================
-- QUESTION 3 - SALES CHANNEL PERFORMANCE 
-- =============================================

-- 1 analysis: bicycle sales by color

-- objective: compare bicycle colors
-- to identify differences in customer preferences

SELECT
    p.Color,
    SUM(m.OrderQty) AS TotalQuantity,
    SUM(m.Revenue) AS TotalRevenue,
    SUM(m.EstimatedProfit) AS TotalProfit

FROM dbo.MarketingAnalysisPanel AS m

JOIN Production.Product AS p
    ON m.ProductID = p.ProductID

WHERE
    m.Category = 'Bikes'
    AND p.Color IS NOT NULL

GROUP BY p.Color

ORDER BY TotalQuantity DESC;


--2 analysis: sales performance by product color

-- objective: identify which product colors
-- generate the highest sales volume and revenue

SELECT
    p.Color,
    SUM(d.OrderQty) AS TotalQuantity,
    SUM(d.LineTotal) AS TotalRevenue

FROM Sales.SalesOrderDetail AS d

JOIN Production.Product AS p
    ON d.ProductID = p.ProductID

WHERE p.Color IS NOT NULL

GROUP BY p.Color

ORDER BY TotalQuantity DESC;

-- 3 analysis: online vs offline sales evolution

SELECT
    SalesYear,
    CASE
        WHEN OnlineOrderFlag = 1 THEN 'Online'
        ELSE 'Offline'
    END AS SalesChannel,
    COUNT(DISTINCT SalesOrderID) AS TotalOrders,
    SUM(Revenue) AS TotalRevenue,
    SUM(EstimatedProfit) AS TotalProfit
FROM dbo.MarketingAnalysisPanel
GROUP BY
    SalesYear,
    OnlineOrderFlag
ORDER BY
    SalesYear,
    SalesChannel;

	-- 4 analysis Product best-seeling

SELECT
    CASE
        WHEN OnlineOrderFlag = 1 THEN 'Online'
        ELSE 'Offline'
    END AS SalesChannel,
    ProductName,
    SUM(OrderQty) AS QuantitySold,
    SUM(Revenue) AS TotalRevenue,
    SUM(EstimatedProfit) AS EstimatedProfit
FROM dbo.MarketingAnalysisPanel
GROUP BY
    OnlineOrderFlag,
    ProductName
ORDER BY
    SalesChannel,
    TotalRevenue DESC;

	-- 5 analysis All category selling online and offline

	SELECT
    CASE
        WHEN OnlineOrderFlag = 1 THEN 'Online'
        ELSE 'Offline'
    END AS SalesChannel,
    Category,
    SUM(Revenue) AS TotalRevenue,
    SUM(EstimatedProfit) AS EstimatedProfit,
    CASE
        WHEN SUM(Revenue) > 0
        THEN SUM(EstimatedProfit) * 100.0
             / SUM(Revenue)
        ELSE NULL
    END AS ProfitMargin
FROM dbo.MarketingAnalysisPanel
GROUP BY
    OnlineOrderFlag,
    Category
ORDER BY
    Category,
    SalesChannel;

	-- analysis Reveneu online and offline

SELECT
    SalesYear AS Ano,
    ROUND(SUM(CASE
        WHEN OnlineOrderFlag = 1 THEN Revenue
        ELSE 0
    END), 2) AS ReceitaOnline,

    ROUND(SUM(CASE
        WHEN OnlineOrderFlag = 0 THEN Revenue
        ELSE 0
    END), 2) AS ReceitaOffline,

    ROUND(SUM(Revenue), 2) AS ReceitaTotal

FROM dbo.MarketingAnalysisPanel
WHERE SalesYear BETWEEN 2011 AND 2014
GROUP BY SalesYear
ORDER BY SalesYear;


-- analysis Profit Online and Offline

SELECT
    SalesYear AS Ano,

    CASE
        WHEN OnlineOrderFlag = 1 THEN 'Online'
        WHEN OnlineOrderFlag = 0 THEN 'Offline'
        ELSE 'Desconhecido'
    END AS CanalVenda,

    ROUND(SUM(Revenue), 2) AS ReceitaTotal,

    ROUND(SUM(EstimatedProfit), 2) AS LucroEstimado,

    ROUND(
        100.0 * SUM(EstimatedProfit)
        / NULLIF(SUM(Revenue), 0),
        2
    ) AS MargemLucroPercentual

FROM dbo.MarketingAnalysisPanel

WHERE SalesYear BETWEEN 2011 AND 2014

GROUP BY
    SalesYear,
    OnlineOrderFlag

ORDER BY
    SalesYear,
    OnlineOrderFlag DESC;