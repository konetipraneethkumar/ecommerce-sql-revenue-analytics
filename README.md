# E-Commerce Revenue & Customer Retention Analysis (MySQL)

## Business Problem
Analyze transactional e-commerce data to evaluate Month-over-Month (MoM) revenue growth, rank top-performing product categories, and identify regional markets with the highest customer retention and Lifetime Value (LTV).

## Database Schema
Relational star/transactional schema connecting `customers`, `orders`, and `order_items` via foreign key constraints:
![Database Schema](schema_eer.png)

## SQL Techniques Used
* **Common Table Expressions (CTEs):** Modularized multi-step aggregations for monthly sales and customer order histories.
* **Window Functions:** Applied `LAG()` to compute MoM revenue growth percentages and `DENSE_RANK()` to rank product categories without rank gaps.
* **Conditional Aggregation & Joins:** Used `LEFT JOIN`, `COALESCE()`, and `CASE WHEN` statements to retain zero-order customers in city-level retention metrics.

## Key Findings
* **Top Retention Market:** Bengaluru recorded the highest repeat purchase rate (**66.67%**) and highest average customer LTV (**₹9,033.33**), followed by Hyderabad (**50.00%** repeat rate).
* **Category Performance:** Electronics generated the highest share of delivered order revenue, followed by Accessories and Home Office.
* **Cancellation Impact:** Filtering out `Cancelled` orders prevented revenue overstatement in Chennai (0% delivered LTV).

## Query Outputs
### City-Wise Repeat Rate & Customer LTV
![City LTV](city_ltv.png)

### Month-over-Month Revenue Growth
![MoM Growth](mom_growth.png)

### Category Revenue Ranking
![Category Rank](category_rank.png)
