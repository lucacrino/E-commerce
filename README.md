# 🛒 E-Commerce Analytics

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?style=flat&logo=postgresql&logoColor=white)
![Tables](https://img.shields.io/badge/8-Tables-3B6D11?style=flat)
![Rows](https://img.shields.io/badge/21264-Rows-7C3AED?style=flat)
![Python](https://img.shields.io/badge/Python-Jupyter-3776AB?style=flat&logo=python&logoColor=white)

End-to-end SQL portfolio project on a European e-commerce dataset.

---

## Table of Contents
- [Project Overview](#project-overview)
- [Schema & ERD](#schema-erd)
- [Dataset Overview](#dataset-overview)
- [Analyses & SQL Techniques](#analyses-sql-techniques)
- [Python Pipeline & Visualisations](#python-pipeline)
- [Key Findings](#key-findings)
- [Repository Structure](#repository-structure)
- [How to Run](#how-to-run)
- [Skills & Tools](#skills-tools)

---

<a id="project-overview"></a>
## 🔎 Project Overview

End-to-end SQL analytics on a synthetic European e-commerce platform.
The dataset spans 2021–2024, covers 8 countries, 12 product categories,
52 suppliers and 1000 customers. Analyses range from revenue time-series
and customer segmentation to cohort retention and RFM scoring — all written
in plain PostgreSQL.

---

<a id="schema-erd"></a>
## 🗺️ Schema & ERD

The schema follows a star/snowflake hybrid. `orders` is the central fact
table, joined to `customers`, `order_items`, and ultimately `products` →
`categories` + `suppliers`.


---

<a id="dataset-overview"></a>
## 📊 Dataset Overview

| Table | Role | Rows | Primary Key | Notes |
|-------|------|------|-------------|-------|
| `categories` | Dimension | 12 | `category_id` | Static lookup table |
| `suppliers` | Dimension | 52 | `supplier_id` | Companies delivering the products |
| `products` | Dimension | 500 | `product_id` | Online catalogue |
| `customers` | Dimension | 1,000 | `customer_id` | Registered to the system |
| `orders` | Fact | 7,000 | `order_id` | Central fact table |
| `order_items` | Fact | 7,500 | `order_item_id` | Bridge: orders × products |
| `reviews` | Fact | 4,000 | `review_id` | Product ratings by customers |
| `returns` | Fact | 1,200 | `return_id` | Return requests on line items |

---

<a id="analyses-sql-techniques"></a>
## 📈 Analyses & SQL Techniques

<details>
<summary>Module A — Revenue & Sales Performance</summary>

| # | Analysis | SQL Concepts |
|---|----------|--------------|
| A1 | Monthly revenue & order volume trend | `EXTRACT` · `GROUP BY` · `AVG` |
| A2 | Revenue by country and loyalty tier | multi-table JOIN · `ARRAY_POSITION` |
| A3 | 3-month rolling revenue average | `AVG() OVER` · `ROWS BETWEEN` |
| A4 | Discount impact on revenue | `CASE WHEN` · `COALESCE` |
| A5 | Pareto revenue by category | `SUM() OVER` · `DENSE_RANK()` |

</details>

<details>
<summary>Module B — Customer Behaviour & Retention</summary>

| # | Analysis | SQL Concepts |
|---|----------|--------------|
| B1 | Customer lifetime value ranking | `INNER JOIN` · `ORDER BY` · `LIMIT` |
| B2 | Top spenders per country | `DENSE_RANK() OVER (PARTITION BY)` |
| B3 | Repeat vs one-time purchasers | `CASE WHEN` · CTE · `ARRAY_POSITION` |
| B4 | Days between consecutive orders | `LAG() OVER()` · `PERCENTILE_CONT()` |
| B5 | RFM customer segmentation | `NTILE(4)` · multi-CTE · `CASE WHEN` |

</details>

<details>
<summary>Module C — Product, Supplier & Operations</summary>

| # | Analysis | SQL Concepts |
|---|----------|--------------|
| C1 | Top products by revenue & margin | CTE · `LIMIT` |
| C2 | Products never reviewed | `LEFT JOIN IS NULL` · `INNER JOIN ` |
| C3 | Return rate by category & reason | multi-CTE · `RANK() OVER()` · `GROUP BY` |
| C4 | Supplier performance | multi-CTE · `DENSE_RANK()` |
| C5 | Shipping method efficiency | `COUNT(DISTINCT)` · CTE |
| C6 | Product rating | `DATE_TRUNC()` · `AVG() OVER(PARTITION BY)` |
| C7 | Inventory risk | `PERCENTILE_CONT()` · `DENSE_RANK() OVER(ORDER BY)` |
| C8 | Data quality audit | `UNION ALL` · `ABS()` |
| C9 | Refund value at risk by supplier | `SUM() OVER()` · `DENSE_RANK()` · multi-CTE |

</details>

---

<a id="python-pipeline"></a>
## 🐍 Python Pipeline & Visualisations

The SQL files in `sql/` remain the **single source of truth**. The notebook `sql_ecommerce_analysis.ipynb` connects to the PostgreSQL database, runs those files and turns each result into a DataFrame and a chart. No query logic is duplicated in Python.

**How it works**

1. **Secure connection** — credentials are stored in a local `credentials.env` file (never committed) and read with `python-dotenv`. A SQLAlchemy engine is built once and reused.
2. **Automatic loading** — the `.sql` file in `sql/queries/` is discovered with `pathlib` and loaded into a dictionary of DataFrames, keyed by file name (`dfs["c3_return_by_category"]`).
3. **Chart per analysis** — each analysis uses the chart type that fits its data (line, bar, Pareto), styled with Seaborn and Matplotlib.
4. **Export** — every chart is saved as a PNG in `outputs/`.

**Selected charts**

| Analysis | Chart type | Output |
|----------|-----------|--------|
| A3 · Rolling revenue | Line | `outputs/monthly_revenue.png` |
| A5 · Pareto by category | Bar + cumulative line | `outputs/pareto_analysis.png` |
| B5 · RFM segments | Horizontal Bar | `outputs/customer_rfm_segmentation.png` |
| C1 · Top Products | Bar + line | `outputs/top_products.png` |
| C3 · Return rate by category | Vertical Bar | `outputs/return_rate.png` |


---

<a id="key-findings"></a>
## 💡 Key Findings

### Revenue & Sales Performance
- 'Beauty & Personal Care' , 'Home & Kitchen' and 'Electronics' are the top 3 categories, generating €1.21M (34%) in combined revenue.
  
- Full-price sales dominate (€2.50M / 2 808 orders, 69.9% of revenue) while basket size remains flat (~1.61–1.64 items) across 0%–20% discounts and edges up only at 25%   (1.69 items), showing no strong lift in items per order from heavier discounting.
  
- Monthly revenue averages €218.5K, peaking in August (€249.1K) before dropping 38% to a November low (€155.0K), while the 3-month rolling average falls 31% from its June peak (€240.4K) to December (€164.8K).

### Customer Behaviour & Retention
- Top 3 customers per country (€206.9K combined across 8 markets) account for ~15.5%–15.8% of national revenue in Sweden and the Netherlands (peaking at 6.1% for a single buyer), compared to just 4.9%–5.8% in larger markets like Italy, Germany and France.
  
- Across delivered orders (€2.55M total across 4 668 customers), repeat buyers with 3+ orders drive 93.75% of revenue (€2.39M; 4 370 buyers), while 2-order buyers contribute 4.61% (€117.79K; 218 buyers) and one-time buyers account for just 1.64% (€41.77K; 80 buyers).

### Product & Operations
- Top 10 products generate €160.03K in revenue (€2.55K gross margin, 47.8% avg margin), led in revenue by 'Raw Honey 500g' (€20.41K; €314.26 margin at 56.51%) and 'Clean Code' (€20.32K; €210.59 margin at 38.09%), while 'Bluetooth Speaker' (€14.58K revenue) delivers the highest margin at €358.71 (60.16%).
  
- Across all 10 categories (2 277 returns out of 6 928 items sold; 32.87% overall return rate), return rates stay between 30.76% (Electronics) and 34.51% (Beauty & Personal Care), with 'changed_mind' ranking as the #1 return reason in half of all categories, followed by 'not_as_described' (Clothing, Sports & Outdoors) and 'wrong_item_sent' (Books, Food & Beverages).
  
- Shipping tiers show no operational differentiation: average delivery times stay around 8 days and average shipping costs hold flat at €6.81–€7.12, meaning premium tiers offer neither faster fulfillment nor lower return rates ('next_day' at 32.97%, 41.42% for 'click_and_collect') than 'standard' (8.61 days; €6.81; 36.08% returns).

- Supplier efficiency varies widely across all 80 suppliers, ranging from 'NovaTech Distributors' (1.07% refund rate; €99.76 refunded on €9.35K) and 'GourmetSelectEU' (4.82%) up to 'KitchenPro Suppliers' (23.92%) and 'PolandDirect 2' (27.27%; €13.77K refunded on €50.48K).
---

<a id="repository-structure"></a>
## 📁 Repository Structure

```
E-commerce/
├── README.md
├── sql_ecommerce_analysis.ipynb              # Python pipeline: SQL → DataFrames → charts
├── credentials_example.env                   # Template for database credentials
│   
├── csv/
│   └── *.csv
├── sql/
│   ├── ddl.sql
│   │   
│   ├── Module A - Revenue & Sales Performance/
|   |   └── A*_query_name.sql
|   |
|   ├── Module B - Customer Behaviour & Retention
|   |   └── B*_query_name.sql
|   |
│   └── Module C - Production & Operations
|       └── C*_query_name.sql   
└── outputs/                                  # Exported charts (.png)
 
```
---

<a id="how-to-run"></a>
## ⚙️ How to Run

Prerequisites: PostgreSQL 18, psql CLI or pgAdmin / DBeaver. For the Python layer: Jupyter Notebook (e.g. via Anaconda).

### 1. SQL layer

```bash
# 1. Clone the repo
git clone [https://github.com/lucacrino/ecommerce-sql-analytics](https://github.com/lucacrino/E-commerce.git)

# 2. Create the database
createdb ecommerce_portfolio

# 3. Run sql/ddl.sql + load data csv/*.csv
psql -d ecommerce_portfolio -f sql/ddl.sql


# 4. Run any analysis
psql -d ecommerce_portfolio -f sql/queries/A5_revenue_contribution.sql
```

### 2. Python layer

**Step 1 — Install the dependencies** (first cell of the notebook):

```python
%pip install pandas sqlalchemy psycopg2-binary python-dotenv matplotlib seaborn
```

**Step 2 — Create your credentials file.** Copy `credentials_example.env`, rename the copy to `credentials.env`, and fill in your own values:

```
DB_HOST=host
DB_PORT=port_number
DB_NAME=db_name
DB_USER=your_user
DB_PASSWORD=your_password
```

> ⚠️ `credentials.env` are not on GitHub. Only `credentials_example.env` (with fake values) belongs in the repository.

**Step 3 — Run the notebook.** Open `sql_ecommerce_analysis.ipynb`, make sure it sits in the repository's main folder (so the `sql/` path resolves), and use **Kernel → Restart & Run All**. The charts are saved in `outputs/`.

---

<a id="skills-tools"></a>
## 🛠️ Skills & Tools

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?style=flat&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=flat&logo=pandas&logoColor=white)
![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-D71F00?style=flat)
![Seaborn](https://img.shields.io/badge/Seaborn-4C8CBF?style=flat)
![Matplotlib](https://img.shields.io/badge/Matplotlib-11557C?style=flat)
![Jupyter](https://img.shields.io/badge/Jupyter-F37626?style=flat&logo=jupyter&logoColor=white)
![Window Functions](https://img.shields.io/badge/Window_Functions-SQL-854F0B?style=flat)
![CTEs](https://img.shields.io/badge/CTEs-SQL-993C1D?style=flat)
![RFM Segmentation](https://img.shields.io/badge/RFM_Segmentation-SQL-533AB7?style=flat)
![Data Quality](https://img.shields.io/badge/Data_Quality_Auditing-SQL-5F5E5A?style=flat)
![Star Schema](https://img.shields.io/badge/Star_Schema_Design-SQL-3B6D11?style=flat)
![Subqueries](https://img.shields.io/badge/Subqueries-SQL-993C1D?style=flat)
![Anti-Join](https://img.shields.io/badge/Anti--Join_Pattern-SQL-854F0B?style=flat)

---

*Data is synthetic and generated for analytical purposes*
