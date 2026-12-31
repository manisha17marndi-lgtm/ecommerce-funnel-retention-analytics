# E-commerce Funnel, Conversion & Retention Analytics

SQL, Python and Power BI analysis of where new users drop off, who comes back, and which acquisition channels bring value, using the public Google Merchandise Store GA4 sample (1 Nov 2020 to 31 Jan 2021).

> **Portfolio project on public, obfuscated sample data.** Findings describe this sample and are not real company performance. Stakeholders in the business requirements document are role-played.

## Headline results

| Metric | Value |
|---|---|
| New users analysed | 257,299 |
| Funnel cohort (7 full days of follow-up) | 238,636 |
| Viewed an item within 7 days | 21.00% |
| Bought within 7 days (conversion) | 1.02% (strict step-by-step funnel: 0.71%) |
| Day 1 / Day 7 / Day 30 return | 4.21% / 0.66% / 0.13% |
| Valid orders / revenue (whole window) | 3,542 / 243,430 USD |
| Revenue in first 7 days / average order value | 185,106 USD / 67.58 USD |
| Revenue per acquired user (7 days) | 0.776 USD |
| Repeat purchase rate (30 days) | 11.06% |

## Dashboard preview

![Overview page](01_Overview.png)

![Funnel page](02_Funnel.png)

![Retention page](03_Retention.png)

![Revenue page](04_Revenue.png)

The Power BI file (`ecommerce_funnel_retention_dashboard.pbix`) is available in the root folder of this repository.

## The business problem

An online store acquires new visitors, but leadership cannot see where they are lost between first visit and purchase, who comes back, or which channels bring customers of real value. The project builds one definition-controlled view of the customer journey and recommends what to investigate or test.

## What I found

1. **Most new users are lost before they view a product.** About 79% never view an item, and about 80% of those who do never add to cart.
2. **Channels and devices convert alike.** Conversion ranged from 0.91% to 1.03% by channel and 0.88% to 1.04% by device. After correcting for multiple comparisons, none of the differences held up.
3. **Few users come back, and December signups returned less.** Day 1 return fell from 5.83% (week of 15 Nov) to 2.81% (week of 27 Dec). November signups returned more than mid and late December signups, and this held after correction. The data cannot say why, because season, traffic mix, promotions and tracking cannot be separated.
4. **Returners are few but buy more.** Users who returned on Day 1 are 4.2% of new users and roughly a quarter of buyers. This is descriptive only and does not show that bringing users back would raise sales.
5. **Tracking caveat.** The add_to_cart event looks under-recorded (43.9% of users who began checkout have no cart event), so a strict funnel understates conversion and cart-stage rates should be read with care.

## Recommendation

Test clearer product entry points for new visitors, with the share of new users who view an item within 7 days as the primary metric (baseline 21.00%). The design, sample size (about 24,100 users per arm for a +5% relative lift), guardrails and decision rules are in the [A/B test proposal](docs/ab_test_proposal.md). It is a proposal, not evidence that the change will work.

## Approach

| Stage | Tool | Output |
|---|---|---|
| Define the problem and metrics | Business requirements document, metric dictionary | Written definitions before any analysis |
| Explore and check the raw data | BigQuery SQL | Data quality log: placeholder order IDs, repeated and reused order IDs, repeated first visits, obfuscated sources |
| Build the data model | BigQuery SQL | Tables for users, events, orders, channel groups and one user-level reporting table |
| Analyse | BigQuery SQL | 7-day funnel, exact-day retention, weekly cohorts, revenue and repeat purchase by channel |
| Validate | Python (Pandas, statsmodels) | Independent recalculation, confidence intervals, Holm-corrected tests, bootstrap for order value |
| Present | Power BI | Four-page dashboard checked against the SQL and Python results |

## Data

- **Source:** `bigquery-public-data.ga4_obfuscated_sample_ecommerce` ([Google Merchandise Store GA4 sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset)).
- **Size in the window:** 4,295,584 events from 270,154 users over 92 days.
- **A user** is a device or browser identifier, not a verified person.

### Data quality findings and the rules they led to

| Finding | Rule applied |
|---|---|
| 906 of 5,692 purchase events have a missing or "(not set)" transaction ID, and 450 have zero revenue | Excluded from valid orders |
| 326 repeated order IDs, and 15 IDs reused by different users | Order key is order ID plus user ID, earliest event kept |
| 147 users have more than one first_visit | Earliest first_visit used |
| 15 users have activity before their first_visit | Excluded from new-user cohorts |
| 30.6% of users have an obfuscated source ("\<Other\>") | Separate "Unclassified" channel group, reported on its own |

Full evidence for each decision is in the [data quality log](docs/data_quality_log.md).

## Validation and AI use

I ran every query and check myself and used an AI assistant to speed up drafting SQL, code and documents. The key results were verified independently: orders, revenue and Day 7 retention were rebuilt in Pandas from the raw events, funnel and retention counts were recomputed from the reporting table, and the Power BI measures were checked against the SQL results. Some definitions changed after review, for example the retention definition and the funnel (see Section 19 of the business requirements document). Details are in the [AI validation example](docs/ai_validation.md).

## Limitations

- Users are devices or browsers, so one person can appear as several users.
- The data is obfuscated and covers three months including the holiday season, with no earlier year to compare.
- Results describe new users in the window only. About 20% of purchasing users had no first visit in the window.
- There is no cost or customer identity data, so there are no return-on-spend or lifetime value claims.
- The 7-day window misses about 21% of eventual first orders, so conversion is a lower bound.
- Group comparisons were chosen after viewing the data, so they are exploratory.

## Repository structure

| Folder | Contents |
|---|---|
| `sql/` | Numbered BigQuery scripts: 00 to 08 explore and check the raw data, 09 to 19 build the data model, 20 to 28 run the funnel, retention and revenue analysis, and 29 to 31 build and check the reporting table |
| `notebooks/` | Python validation notebook: independent recalculation, significance tests, bootstrap and charts |
| `docs/` | Business requirements, metric and data dictionary, data quality log, AI validation example, A/B test proposal, case study and chart images |
| Root folder | Dashboard screenshots (`01_Overview.png` – `04_Revenue.png`) and the Power BI file |

## How to reproduce

1. Create a free Google Cloud project and use the BigQuery sandbox. Create a dataset named `ga4_project` in the US location.
2. Open the scripts in `sql/` and replace the project ID `ga4-funnel-project-515805` with your own.
3. Run the scripts in numeric order. Compare each result with the values in the [data quality log](docs/data_quality_log.md).
4. Open the notebook in Google Colab, sign in to the same Google account, and run the cells from the top.
5. Load `rpt_user_metrics` and `orders` into Power BI Desktop, or open the supplied `.pbix` file.

## Documentation

- [Case study (2 pages, PDF)](docs/Case_Study.pdf): the question, findings, recommendation and limitations
- [Business requirements document (v0.2)](docs/BRD_v0.2.md): the business problem, scope, definitions and what changed after the analysis
- [Metric and data dictionary](docs/metric_and_data_dictionary.md): how every metric is defined and what each table contains
- [Data quality log](docs/data_quality_log.md): what was found in the data and every decision taken
- [A/B test proposal](docs/ab_test_proposal.md): the proposed experiment, its metrics, sample size and decision rules
- [AI validation example](docs/ai_validation.md): how AI-drafted work was checked independently

## Author

Manisha Marndi | [LinkedIn](https://www.linkedin.com/in/manisha-marndi-0034792b3/)
