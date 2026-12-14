# \# Olist E-Commerce Analysis: SQL + Tableau

# 

# An end-to-end analysis of 100k+ Brazilian e-commerce orders (Olist dataset) using \*\*MySQL\*\* for data checks and analysis and \*\*Tableau Public\*\* for the dashboard.

# 

# \*\*Live dashboard:\*\* \[View on Tableau Public](https://public.tableau.com/app/profile/bibek.kumbhakar/viz/OlistE-CommerceAnalysis\_17972509714050/Dashboard1)

# 

# !\[Dashboard](dashboard/dashboard.png)

# 

# \## Dataset

# 

# \[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle: 9 related tables (orders, order items, customers, products, sellers, payments, reviews, geolocation, category translation) covering Sep 2016 to Oct 2018. The CSV files are not included in this repo; download them from Kaggle.

# 

# \## Key Findings

# 

# \- \*\*Revenue grew about 9x in 2017.\*\* Monthly revenue rose from R$112k (Jan 2017) to R$988k (Nov 2017, likely Black Friday), then flattened to near-zero growth by spring 2018. Total revenue in the analysis window: R$13.2M.

# \- \*\*Late deliveries hurt satisfaction badly.\*\* Late orders (8% of all orders) average a review score of 2.57 vs 4.30 for on-time orders, a 40% drop.

# \- \*\*Retention is a major gap.\*\* Only 3% of customers (2,801 of 93,358) placed a second order.

# \- \*\*Sao Paulo dominates.\*\* SP earns R$5.06M, more than the next four states combined, and has the fastest delivery (8.7 days). Bahia is the slowest among the top 10 states (19.3 days).

# \- \*\*Order value matters more than order count.\*\* Watches \& gifts ranks 2nd in revenue with about 36% fewer orders than health \& beauty, because the average order is about R$212 vs R$110 for bed, bath \& table.

# \- \*\*Seller concentration varies by state.\*\* In Minas Gerais the top seller earns 1.8x the runner-up, while Sao Paulo's top three sellers are close together.

# 

# \## Data Quality Checks and Assumptions

# 

# \- Analysis uses \*\*delivered orders only\*\* (96,478 of 99,441 orders, 97%).

# \- Monthly trends use \*\*Jan 2017 to Aug 2018\*\*; the first and last months of the dataset are incomplete.

# \- 8 delivered orders had no delivery date and were excluded from delivery-time calculations.

# \- 775 orders had no items (all non-delivered), so they are excluded from revenue.

# \- 547 orders had more than one review; reviews were averaged to one score per order using a SQL view (`order\_review\_summary`) to avoid double counting.

# \- Repeat customers are identified with `customer\_unique\_id`, since `customer\_id` changes with every order.

# \- Revenue is the sum of item prices in Brazilian reais (R$) and excludes shipping.

# \- State charts use the \*\*customer's\*\* state; the seller ranking uses the \*\*seller's\*\* state.

# 

# \## SQL Skills Used

# 

# Joins (including LEFT JOIN across 4 tables), CTEs, CASE expressions, views, aggregate functions, date functions, and window functions (`RANK() OVER (PARTITION BY ...)` and `LAG()`).

# 

# \## Project Structure

# 

# \- `sql/01\_create\_tables.sql`: creates the database and 8 tables

# \- `sql/02\_data\_checks.sql`: data quality checks and the review summary view

# \- `sql/03\_business\_questions.sql`: 7 business questions

# \- `dashboard/`: CSV exports used by Tableau, plus a dashboard screenshot

# 

# \## How to Reproduce

# 

# 1\. Download the dataset from Kaggle and install MySQL 8.

# 2\. Run `sql/01\_create\_tables.sql`, then load each CSV into its table with `LOAD DATA LOCAL INFILE`.

# 3\. Run `sql/02\_data\_checks.sql`, then `sql/03\_business\_questions.sql`.

# 4\. Export the query results as CSV and open them in Tableau Public.

# 

# \## Tools

# 

# MySQL 8, MySQL Workbench, Tableau Public, Git/GitHub

# 

# \## Author

# 

# Bibek Kumbhakar

