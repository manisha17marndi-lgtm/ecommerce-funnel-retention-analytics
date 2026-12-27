# ecommerce-funnel-retention-analytics
SQL, Python and Power BI analysis of funnel drop-off, cohort retention and channel revenue quality (GA4 sample data)

## Documentation

- [Metric and data dictionary](docs/metric_and_data_dictionary.md): how every metric is defined and what each table contains
- [Data quality log](docs/data_quality_log.md): what was found in the data and every decision taken
- [AI validation example](docs/ai_validation.md): how AI-drafted work was checked independently
- [Business requirements document (v0.2)](docs/BRD_v0.2.md): the business problem, scope, definitions and what changed after the analysis

# Power BI dashboard

Four-page report on new-user funnel, retention and revenue for the Google Merchandise Store GA4 sample (1 Nov 2020 to 31 Jan 2021). Portfolio project on public, obfuscated data, not real company performance.

## Files

| File | What it is |
|---|---|
| 01_Overview.png | Headline numbers, monthly comparison, key insight, definitions |
| 02_Funnel.png | Funnel by stage, with conversion by channel and device |
| 03_Retention.png | Weekly cohort heatmap, retention by channel, Day 1 return trend |
| 04_Revenue.png | Revenue, order value and repeat purchases by channel and month |
| ecommerce_funnel_retention_dashboard.pbix | The Power BI report (open with Power BI Desktop, free, Windows) |

## Business question each page answers

| Page | Question |
|---|---|
| Overview | How many new users bought, and how does it change month to month? |
| Funnel | Where do new users drop off, and does it differ by channel or device? |
| Retention | Who comes back, and do cohorts or channels differ? |
| Revenue | Which channels bring revenue, and do they differ in order value or repeat purchases? |

## Notes
- The report uses an imported snapshot of the BigQuery tables `rpt_user_metrics` and `orders`. Refreshing it requires access to the BigQuery project.
- Every number was checked against the SQL results and an independent Pandas calculation. See `docs/data_quality_log.md`.
- Definitions: `docs/metric_and_data_dictionary.md`.
