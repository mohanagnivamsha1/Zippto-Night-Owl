# 🌙 Zippto Night Owl – Are Late-Night Orders Making or Losing Money?

### Data Analyst (Gen AI) | Round 2 Build Challenge

**Project Type:** Business Analytics | SQL | Unit Economics | Experiment Analysis | Dashboarding

**Analysis Period:** Since launch – 28 September 2026 onwards  
**Night Order Window:** 12:00 AM – 04:00 AM IST  
**Tools:** Microsoft SQL Server, SQL, Google Looker Studio, Google Sheets and Generative AI tools

---

## 🔗 Project Deliverables

| Deliverable | Link |
|---|---|
| Interactive Dashboard | [Open Looker Studio Dashboard](https://datastudio.google.com/reporting/bbdf5626-21ea-4d7d-b2a7-8dd345ce0666) |
| Complete Analytics Report | [View Google Docs Report](https://docs.google.com/document/d/1VUJWM0gO-ZLaJ5zBU2bDthV6blRg9jJqvvWsAr3bgm4/edit?usp=sharing) |
| Source Code and SQL Queries | Available in this GitHub repository |
| CFO Executive Memo | Available in the `Report/` folder |

---

## 1. Business Problem

Late-night delivery operations can generate additional revenue and improve customer convenience. However, operating during late-night hours can also increase delivery costs, store operating expenses and other operational challenges.

Zippto wants to understand whether its late-night delivery operations are financially sustainable.

The central business question is:

**Are late-night orders creating profitable growth, or are they increasing operational losses?**

This project analyzes late-night order performance, customer behaviour, city-level economics, delivery performance and promotional experiment results to provide actionable recommendations to management.

## 2. Project Objectives

The analysis focuses on the following objectives:

- Measure late-night order volume and its contribution to overall business activity.
- Compare night and day average order value (AOV).
- Evaluate on-time delivery performance.
- Calculate revenue and contribution margin per order.
- Identify cities with the highest late-night financial losses.
- Analyze customer repeat-purchase behaviour.
- Compare night and day refund rates.
- Evaluate the impact of a free-delivery experiment.
- Recommend actions to improve late-night profitability.

## 3. Business Definitions and Scope

| Business Term | Definition |
|---|---|
| Night Orders | Orders placed between 00:00 and 04:00 IST |
| Day Orders | Orders outside the defined night window |
| Since Launch | Orders placed on or after 28 September 2026 |
| Delivered Orders | Cleaned orders with delivered status |
| Night Repeat Customer | Customer with two or more night orders |
| Contribution Margin | Net revenue less applicable variable and allocated operating costs |

The analysis uses cleaned, delivered orders for the primary operational and financial comparisons. Refund records and experiment assignments are analyzed separately where applicable.

## 4. Tools and Technologies

| Tool | Purpose |
|---|---|
| Microsoft SQL Server | Database management and analytical queries |
| SQL | Data cleaning, validation, joins, aggregations and business analysis |
| Google Sheets | Supporting data handling and CSV preparation |
| Google Looker Studio | Interactive business dashboard |
| Generative AI | Analytical assistance, documentation and workflow support |

## 5. Repository Structure

```text
Zippto-Night-Owl/
│
├── README.md
│
├── Data/
│   ├── customers_summary.csv
│   └── zippto_dashboard_daily.csv
│
├── Report/
│   ├── Zippto Night Owl – Data Analytics & Business Insights Report _ Round 2.pdf
│   └── Zippto_Night_Owl_CFO_Memo_Executive_Decision.pdf
│
└── SQL/
    ├── 00_Database_Inspection.sql
    ├── 01_Full_Schema.sql
    ├── 02_Data_Quality_Validation.sql
    ├── 03_Twelve_Business_Questions.sql
    ├── 04_City_Cost_Reconciliation.sql
    ├── 05_Unit_Economics.sql
    ├── 06_Experiment_Analysis.sql
    └── 07_Dashboard_Data_Export.sql
```

## 6. Data Preparation and Quality Validation

The project follows a structured SQL-based data preparation process.

Key data-quality checks included:

- Identification and removal of repeated order IDs.
- Identification of exact duplicate records.
- Exclusion of test orders.
- Standardization of city names.
- Timestamp interpretation and IST conversion.
- Validation of missing delivery-time information.
- Identification and reconciliation of refund records.
- Validation of order status and financial fields.

### Data Cleaning Summary

| Metric | Result |
|---|---:|
| Raw order rows | 340,249 |
| Rows after deduplication | 336,547 |
| Repeated order ID rows removed | 3,702 |
| Test orders excluded | 900 |
| Cleaned orders | 335,647 |
| Delivered orders after cleaning | 316,981 |

These validation steps establish the cleaned order base used for subsequent analysis.

## 7. Key Business Findings

The following results are based on the cleaned, since-launch analysis.

### A. Night Order Performance

| Metric | Result |
|---|---:|
| Total delivered orders | 173,726 |
| Night orders | 29,343 |
| Day orders | 144,383 |
| Night order share | 16.89% |
| Night AOV | ₹475.08 |
| Day AOV | ₹575.30 |

Night orders represent 16.89% of delivered orders in the since-launch analysis. However, the average night order value is lower than the day average.

### B. Delivery Performance

| Metric | Night | Day |
|---|---:|---:|
| On-time delivery | 80.31% | 66.58% |

Night delivery performance is stronger on the on-time metric, although other financial and customer experience indicators also need consideration.

### C. Night Unit Economics

| Financial Metric | Amount |
|---|---:|
| Night contribution before store costs | ₹13,45,908.66 |
| Allocated night-store costs | ₹20,97,600.00 |
| Final night contribution | **–₹7,51,691.34** |
| Night contribution per order | **–₹25.62** |
| Day contribution per order | ₹94.88 |

**Key insight:** Late-night operations generate positive contribution before allocated night-store costs, but become loss-making after those costs are included.

### D. City-Level Night Contribution

| City | Contribution per Night Order |
|---|---:|
| Hyderabad | –₹56.49 |
| Gurugram | –₹55.24 |
| Mumbai | –₹13.36 |
| Bengaluru | –₹5.61 |

Hyderabad and Gurugram require the highest priority for late-night cost optimization.

### E. Customer Repeat Behaviour

| Metric | Result |
|---|---:|
| Customers with night orders | 8,968 |
| Customers with 2 or more night orders | 7,687 |
| Night repeat rate | 85.72% |

The observed repeat rate indicates strong repeat behaviour among customers with night orders.

### F. Refund Performance

| Metric | Night | Day |
|---|---:|---:|
| Refund rate | 2.72% | 1.81% |

The higher night refund rate indicates an opportunity to investigate late-night fulfilment and service-quality issues.

### G. Free-Delivery Experiment

| Metric | Control | Free Delivery |
|---|---:|---:|
| Assigned users | 20,902 | 21,098 |
| Night orders | 13,589 | 15,754 |
| Night orders per assigned user | 0.6501 | 0.7467 |

**Observed lift: approximately 14.86%.**

The free-delivery group recorded more night orders per assigned user than the control group. However, increased order volume does not automatically establish increased profitability. Incremental promotional and fulfilment costs should be evaluated before scaling the initiative.

## 8. Financial Interpretation

The analysis highlights an important distinction between demand and profitability.

Late-night customers are active, repeat behaviour is strong, and delivery performance is relatively good. However, night-store operating costs exceed the contribution generated before those costs.

This means that order growth alone is not a sufficient success metric for late-night operations.

Management should focus on improving contribution per order and store-night utilization while maintaining customer experience.

## 9. Business Recommendations

Based on the findings, the following actions are recommended:

1. **Optimize before scaling:** Avoid expanding late-night operations without improving contribution economics.
2. **Prioritize Hyderabad and Gurugram:** Investigate store utilization, rider costs and order density in these cities.
3. **Improve order economics:** Review delivery fees, promotional incentives and operational costs.
4. **Reduce refunds:** Investigate the higher late-night refund rate and identify recurring fulfilment issues.
5. **Evaluate free delivery carefully:** Measure incremental contribution rather than relying only on order-volume lift.
6. **Monitor store-night performance:** Track orders per store-night and allocated operating cost.
7. **Build a recurring performance review:** Monitor night contribution, AOV, refund rate, repeat rate and on-time delivery.

## 10. SQL Analysis Workflow

The SQL folder contains eight scripts organized by analytical workflow:

| Script | Purpose |
|---|---|
| 00_Database_Inspection.sql | Database and source-table inspection |
| 01_Full_Schema.sql | Table structure and schema preparation |
| 02_Data_Quality_Validation.sql | Data-quality checks and validation |
| 03_Twelve_Business_Questions.sql | Analysis of the twelve business questions |
| 04_City_Cost_Reconciliation.sql | City-level store-cost allocation and reconciliation |
| 05_Unit_Economics.sql | Revenue, cost and contribution analysis |
| 06_Experiment_Analysis.sql | Free-delivery experiment analysis |
| 07_Dashboard_Data_Export.sql | Preparation of dashboard-ready analytical data |

The scripts are intended to provide a transparent record of the analytical workflow.

## 11. Dashboard Overview

The Google Looker Studio dashboard presents the project's operational and financial metrics.

**Dashboard:** [Open Interactive Zippto Night Owl Dashboard](https://datastudio.google.com/reporting/bbdf5626-21ea-4d7d-b2a7-8dd345ce0666)

The dashboard data files are available in the `Data/` folder:

- `zippto_dashboard_daily.csv`
- `customers_summary.csv`

These files support the dashboard's daily operational and customer-level analysis.

## 12. Limitations and Considerations

- The findings are based on the supplied dataset and its available observation period.
- Contribution results depend on the specified revenue, rider-cost and night-store-cost allocation methodology.
- The observed experiment lift should not be treated as proof of long-term profitability.
- Customer repeat behaviour does not independently establish customer lifetime value.
- City-level performance should be considered alongside order volume and store-night utilization.
- Further validation is recommended before making large-scale operational or promotional decisions.

## 13. Final Conclusion

**Late-night demand exists, but current late-night operations are not financially sustainable after allocated store costs.**

The analysis identifies opportunities to improve city-level economics, reduce refunds, optimize operational costs and evaluate promotional effectiveness.

The recommended management approach is to optimize existing late-night operations, validate the financial impact of interventions and scale only when sustainable contribution economics are demonstrated.

---

## 📄 Detailed Project Documentation

For the full business analysis, calculations, interpretation and management recommendations, refer to the following:

- [Complete Analytics Report – Google Docs](https://docs.google.com/document/d/1VUJWM0gO-ZLaJ5zBU2bDthV6blRg9jJqvvWsAr3bgm4/edit?usp=sharing)
- [Interactive Dashboard – Looker Studio](https://datastudio.google.com/reporting/bbdf5626-21ea-4d7d-b2a7-8dd345ce0666)
- [CFO Executive Memo](https://docs.google.com/document/d/1kjmRV9lmfqaj0LQ2hiy-vMqY7psrxurBhPiWQljs4TI/edit?usp=sharing)

## 👨‍💻 Project Information

**Project:** Zippto Night Owl – Data Analyst (Gen AI) Round 2 Build Challenge

**Repository:** [mohanagnivamsha1/Zippto-Night-Owl](https://github.com/mohanagnivamsha1/Zippto-Night-Owl)

**Prepared as:** Individual analytical project submission.

**Focus:** SQL-based analytics, business problem-solving, financial analysis, experimentation and dashboard storytelling.

*This project demonstrates an end-to-end analytical approach, from data validation and SQL analysis to dashboard reporting and business recommendations.*
