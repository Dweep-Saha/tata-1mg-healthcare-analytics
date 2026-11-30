# Tata 1mg Healthcare Analytics: SQL Server + Power BI

An end-to-end analytics project on an online pharmacy and diagnostics platform. I answered **8 business questions** with **T-SQL (SQL Server)** and turned the findings into a **4-page Power BI dashboard** that tells one story: how the business performed, where deliveries break, what happened during flu season, and where operations and savings stand.

> The business questions and dataset come from the *Tata 1mg SQL Project: A Year in the Analytics Team* brief by [@analyticswithayushi](https://github.com/Ayushi0214). I wrote and validated the solutions in SQL Server (T-SQL) and designed the Power BI dashboard.

---

## Tools

| Area | Tools |
|---|---|
| Database | Microsoft SQL Server (Express), SQL Server Management Studio |
| SQL skills | CTEs, window functions (`RANK`, `DENSE_RANK`, `LAG`, `SUM() OVER`), conditional aggregation, multi-table and self joins, `DATEDIFF`, `DATEPART(ISO_WEEK)` |
| BI | Power BI Desktop, DAX (measures, calculated columns, `RANKX`, `LOOKUPVALUE`), relationships and a Date table |
| Helper scripts | Python (table preparation and loading into SQL Server) |

## Data model

![Data model](images/tata_1mg_schema.webp)

Nine tables: `cities`, `customers`, `products`, `orders`, `order_items`, `lab_tests`, `phlebotomists`, `lab_bookings` and `consultations`. The eight questions use the first eight; `consultations` was not needed.

## Business questions and key findings

| # | Business question | Key finding | Query |
|---|---|---|---|
| 1 | Last month at a glance | Oct 2026: 1,800 orders, 1,658 delivered, ₹18,97,452 revenue, AOV ₹1,144. About 7.9% of orders never became revenue. | [q01](sql/queries/q01_last_month_at_a_glance.sql) |
| 2 | Where our orders come from | Delhi (16.74%), Bengaluru (15.00%) and Mumbai (13.10%) bring about 45% of all orders. | [q02](sql/queries/q02_where_orders_come_from.sql) |
| 3 | The 60-minute promise | 9.2% of express orders take over 60 minutes, but in Pune it is 28.22% (next worst: Delhi 8.13%). A Pune problem, not a national one. | [q03](sql/queries/q03_60_minute_promise.sql) |
| 4 | National spike or regional? | Fever & Cold sales in Sep–Oct grew 58.5% YoY. North almost doubled (+98.5%). | [q04](sql/queries/q04_national_spike_or_regional.sql) |
| 5 | Tracking the dengue wave | Fever-panel bookings jumped in Delhi (week 38), then Jaipur (39), then Lucknow (40), peaking one week apart. | [q05](sql/queries/q05_tracking_the_wave.sql) |
| 6 | What ran out, and where | Delhi and Gurugram account for 77 of 88 out-of-stock orders. Hydrolyte ORS, Koflin DX Syrup and Feverol 650 were hit hardest. | [q06](sql/queries/q06_what_ran_out.sql) |
| 7 | Top phlebotomists by city | `DENSE_RANK` returns the top 3 per city with ties included (42 names in total). Delhi has a tie at rank 2. | [q07](sql/queries/q07_top_phlebotomists_by_city.sql) |
| 8 | Savings from generics | 6,593 items were switched to generics, saving customers ₹7,77,909. Diabetes saves the most (₹2.75 lakh). | [q08](sql/queries/q08_savings_from_generics.sql) |

The full question list is in [`sql/Questions_List.txt`](sql/Questions_List.txt).

## Dashboard

A PDF export of the report is in [`powerbi/`](powerbi/Tata_1mg_Analytics_Dashboard.pdf).

**1. Business Overview** (Q1, Q2): KPI cards, monthly revenue trend, top 10 cities, order status split.
![Business Overview](images/01_business_overview.png)

**2. Delivery Performance** (Q3): express breach rate by city and a volume-versus-breach scatter.
![Delivery Performance](images/02_delivery_performance.png)

**3. Flu Season Story** (Q4, Q5, Q6): regional YoY sales, weekly fever-panel bookings and out-of-stock products.
![Flu Season Story](images/03_flu_season_story.png)

**4. Operations & Savings** (Q7, Q8): top phlebotomists by city and generics savings by category.
![Operations and Savings](images/04_operations_savings.png)

## Business recommendations

The numbers above point to a few concrete actions:

1. **Fix Pune's last-mile first (Q3).** Pune breaks the 60-minute express promise 28.22% of the time, about 3.5x the next worst city. It has roughly 8% of express orders but about 26% of all breaches. Without Pune the national breach rate falls to 7.5%, so this is a local operations fix, not a national one.
2. **Pre-stock fever and cold products in the North before flu season (Q4, Q6).** North sales grew 98.5% YoY. Delhi and Gurugram account for 77 of the 88 out-of-stock orders, mostly Hydrolyte ORS, Koflin DX Syrup and Feverol 650. Stock these three before September.
3. **Use the city-to-city pattern as an early warning (Q5).** Fever-panel bookings rose in Delhi first, then Jaipur, then Lucknow, about one week apart. Move phlebotomists and test kits to the next city before the wave arrives.
4. **Invest where the volume is (Q2).** Delhi, Bengaluru and Mumbai bring about 45% of all orders. Prioritise warehouse capacity and marketing there.
5. **Investigate the 7.9% of orders that never become revenue (Q1).** In October 2026, 95 orders were cancelled and 47 were returned. Finding the main cancellation reasons is the quickest way to recover revenue.
6. **Lead the generics campaign with Diabetes (Q8).** Diabetes patients save the most (₹2.75 lakh, about 35% of total savings), so the "Save with generics" campaign should start there.

## A few DAX measures

```DAX
Revenue = CALCULATE(SUM(orders[order_value]), orders[order_status] = "Delivered")

Breach % = DIVIDE([Breached Orders], [Express Orders])

Rank in City = RANKX(ALL(phlebotomists[phlebotomist_id], phlebotomists[phlebotomist_name]), [Collected], , DESC, DENSE)

Customer Savings = CALCULATE(SUM(order_items[saving]), order_items[item_status] = "Fulfilled")
```

## Notes and assumptions

- Revenue and AOV count only orders with status `Delivered`.
- **Q3:** `DATEDIFF(MINUTE)` counts clock-minute boundaries rather than elapsed time, so breaches are measured in seconds (`> 3600`).
- **Q5:** a lab booking's city is the phlebotomist's city. Weeks use ISO numbering. `LAG` compares with the city's previous available week, so Lucknow's week 40 is compared with week 38 (no bookings in week 39). The first and last weeks of the data are partial.
- **Q8:** `products` is joined twice (bought item and original branded item). A `LEFT JOIN` keeps non-switched items in the total, and `COALESCE` shows 0 savings for categories with no switches.
- In SQL, percentage columns are shown as text with a `%` sign for readability. Power BI uses numeric measures.
- In the dashboard, the city slicer on page 4 is isolated with *Edit interactions* so national KPIs do not change when a city is selected.

## Repository structure

```
tata-1mg-healthcare-analytics/
├── README.md
├── images/          dashboard screenshots and data model
├── sql/
│   ├── Questions_List.txt
│   └── queries/     q01 ... q08 (T-SQL)
├── powerbi/         dashboard PDF export
└── scripts/         helper scripts (source data is not included)
```

## How to reproduce

1. Obtain the dataset from the original project brief (source data is not redistributed in this repository).
2. Create a database in SQL Server and load the nine tables (the scripts in `scripts/` or the SSMS Import Wizard).
3. Run the queries in `sql/queries/` in order.
4. Rebuild the report in Power BI Desktop using the data model above. The Power BI file is not included because it embeds the source data.

## Credits

Business questions and dataset: *Tata 1mg SQL Project: A Year in the Analytics Team* by [@analyticswithayushi](https://github.com/Ayushi0214).

## Author

Dweep Saha · [LinkedIn](https://www.linkedin.com/in/DweepSaha) · [Email](mailto:dweep8658@gmail.com)
