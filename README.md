# GlobalVision ARR Analytics Challenge
To set up the environment, run pip install -r requirements.txt.
This project provides a comprehensive data pipeline to analyze the **Annual Recurring Revenue (ARR)** evolution for GlobalVision. The solution leverages **dbt Core** for data transformation within a PostgreSQL environment and **Python** for sequential data visualization.
You can watch the 5-minute technical walkthrough of this solution here:
[**Watch the Video Presentation**](https://drive.google.com/file/d/1T23c2PagL4vxwQSKjcv1rjTxiDgtGWZk/view?usp=sharing)

## Project Architecture

The data pipeline follows a modular Medallion-style architecture to ensure scalability and data integrity:

1.  **Staging (`stg_subscriptions`)**: Initial data cleaning, handling scientific notation in subscription IDs, and type casting.
2.  **Intermediate (`int_monthly_revenue`)**: Implementation of a **Date Spine** strategy. This generates a continuous temporal dimension to capture an ARR "snapshot" on the **final day of every month**, ensuring no gaps in financial reporting.
3.  **Marts (`fct_arr_changes`)**: Core business logic layer. It utilizes window functions (`LAG`) to compare Month-over-Month (MoM) metrics and categorize changes into: *New, Upgrade, Downgrade, Churn, Reactivation,* and *No-change*.

##  Technical Stack

* **dbt Core** (Postgres Adapter)
* **PostgreSQL**
* **Python 3.x** (Libraries: pandas, matplotlib, psycopg2)

##  Data Quality & Validation (QA)

The project includes 5 automated dbt tests to guarantee the reliability of the business metrics:
* **Uniqueness & Non-nullability**: Verified for all subscription primary keys.
* **Accepted Values**: Validation for all revenue change categories.
* **Logical Filtering**: The model automatically identifies and excludes corrupted records, such as subscriptions with end dates preceding start dates (e.g., record ending in `5f9ak8`). You can find them in schema.yml

##  Business Assessment Results

Based on the dbt models and the `arr_evolution_sequential.jpg` visualization:

| Question | Answer | Justification |
| :--- | :--- | :--- |
| **ARR Category & Value (Jan 2024)** | **Category:** `No-change` / **Value:** `$0.00` | The account sits on a stable $18,900 plateau. There was zero variance compared to the previous month. |
| **ARR Change Category (Dec 2025)** | **Category:** `No-change` | The 2-year projection indicates that revenue remains constant on the month's final day. |
| **ARR Category & Value (Sept 2023)** | **Category:** `Downgrade` / **Value:** `-$10,382.40` | Reflects the net negative impact of transitioning from a ~$29k baseline to a ~$19k baseline. |
| **Customer ARR (Dec 2025)** | **Value:** `$18,900.00` | Represents the committed annual recurring revenue at the final stabilization point. |

---
*Developed by Marco Salani Poles - 2026*
