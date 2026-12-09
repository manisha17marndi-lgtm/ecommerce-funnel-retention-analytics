# Business Requirements Document

**E-commerce Funnel, Conversion & Retention Analytics Initiative**

Prepared by: [Your Name], Data Analyst | Version 0.2 (Draft) | [Date]

> **Portfolio disclosure:** This is a portfolio project. It analyses the publicly available, obfuscated Google Merchandise Store GA4 sample dataset. Stakeholders and business context are role-played for practice. No real company has endorsed or reviewed this work, and findings must not be presented as real company performance.

## Document Control

| Field | Detail |
|---|---|
| Document title | BRD – E-commerce Funnel, Conversion & Retention Analytics |
| Project name | Product Funnel, Conversion & Customer Retention Analytics |
| Prepared by | [Your Name], Data Analyst |
| Business sponsor (role-played) | Head of E-commerce / Growth |
| Reviewers (role-played) | Product Manager, CRM Lead, Marketing Lead |
| Version / status | 0.2 – Draft, revised after analysis, pending stakeholder review |
| Classification | Public sample data – portfolio use |
| Analysis window | 1 Nov 2020 – 31 Jan 2021 |

### Version history

| Version | Date | Author | Change |
|---|---|---|---|
| 0.1 | [Date] | [Your Name] | Initial draft |
| 0.2 | [Date] | [Your Name] | Definitions revised after data exploration and validation; baselines filled in; open questions resolved (see Section 19) |

## 1. Project Background

An online retailer is acquiring new visitors and customers, but leadership cannot yet explain where visitors are lost between first visit and purchase, which visitors come back, or which acquisition channels bring customers who generate real revenue rather than traffic. Product, CRM and marketing decisions are currently made from headline totals (sessions, revenue) without a structured, definition-controlled view of the customer journey.

This initiative builds a reproducible analytical system covering funnel conversion, cohort retention and revenue quality, so that teams can decide what to investigate, test or change.

## 2. Business Problem Statement

Management cannot currently answer three questions with confidence:

1. At which step of the purchase journey do we lose the largest share of users, and does this differ by device or channel?
2. Which user cohorts and channels return to the site, and which do not?
3. Which acquisition channels produce meaningful revenue per acquired user?

## 3. Business Objective

Identify measurable friction points in the purchase funnel, quantify retention by cohort and channel, and recommend prioritised product, CRM and marketing actions, including one proposed A/B test, so that teams focus effort where evidence shows the largest opportunity.

### 3.1 Success metrics (KPIs)

| KPI | Definition (see Section 8) | Baseline (measured) | Target |
|---|---|---|---|
| User-to-purchase conversion rate | Funnel cohort users with a valid order within 7 days of first visit ÷ funnel cohort users | 1.02% (2,424 of 238,636); strict sequential funnel 0.71% | N/A (diagnostic) |
| Stage conversion / drop-off | Per Section 8 | Reach-based, share of cohort: view item 21.00%, add to cart 4.04%, begin checkout 3.03%, purchase 1.02% | N/A (diagnostic) |
| Day 1 / 7 / 30 retention | Session return on exactly day N, per Section 8 | 4.21% / 0.66% / 0.13% | N/A (diagnostic) |
| Revenue per acquired user | Revenue in the first 7 days ÷ funnel cohort users | 0.776 USD (observed, not lifetime value) | N/A (diagnostic) |
| Repeat purchase rate | Buyers with more than one valid order in 30 days ÷ buyers | 11.06% (258 of 2,333) | N/A (diagnostic) |

Note: this is a diagnostic project. No improvement targets are claimed. Targets are set only in the proposed A/B test (Section 6.2), based on the measured baseline.

## 4. Business Questions This Analysis Must Answer

| # | Question | Primary stakeholder |
|---|---|---|
| BQ1 | At which funnel stage is the largest percentage of new users lost? | Product |
| BQ2 | Does conversion differ by device category or acquisition channel, and are the differences large enough to investigate? | Product, Marketing |
| BQ3 | Could tracking gaps or missing events explain the apparent drop-off? | Analytics / Engineering |
| BQ4 | Which signup-week cohorts retain better at Day 1, Day 7 and Day 30? | CRM |
| BQ5 | Does retention differ by acquisition channel, and does it change over the window? | CRM, Marketing |
| BQ6 | What are revenue, AOV, revenue per acquired user and repeat purchase rate by channel and cohort? | Marketing, Leadership |
| BQ7 | What should the team investigate or test first, and how should success be measured? | All |

## 5. Scope

### 5.1 In scope

- Extraction and transformation of GA4 event data into users, events and orders tables (BigQuery SQL)
- Data cleaning, quality checks and a data-quality report
- Relational model in PostgreSQL (or MySQL) with documented keys and grain
- User-based funnel analysis, with device and channel breakdowns
- Cohort retention analysis (Day 1, 7, 30)
- Revenue and customer-behaviour metrics
- Independent recalculation of key metrics in Python
- Four-page Power BI dashboard
- Business recommendations and one proposed A/B test
- AI-assisted validation workflow with documented independent verification

### 5.2 Out of scope

- Predictive modelling (churn or purchase propensity)
- Customer lifetime value (observed revenue over a short window is not LTV)
- Causal claims about channels or features
- Product-level recommendations and merchandising decisions
- Real-time scoring, automation, or campaign execution
- Running the proposed A/B test

## 6. Expected Outcomes

### 6.1 Analytical outputs

- Funnel with stage counts, conversion and drop-off, segmented by device and channel
- Cohort retention matrix and heatmap
- Revenue metrics by cohort and channel
- Ranked list of findings with supporting evidence and stated limitations

### 6.2 Proposed experiment

One A/B test proposal tied to the largest evidence-supported funnel problem, containing: hypothesis, eligible population, primary metric, guardrail metrics, minimum detectable effect, sample size and duration. This is a proposal, not proof that the change will improve conversion.

## 7. Stakeholders

| Stakeholder (role-played) | Interest | Needs from this analysis |
|---|---|---|
| Product team | Funnel friction | Where users drop off; segments to investigate |
| CRM / Retention team | Returning users | Cohort retention; which cohorts and channels fade |
| Marketing team | Channel spend | Channel quality: revenue per acquired user, not just traffic |
| Business leadership | Growth and revenue | Executive view; prioritised recommendations |
| Analytics / Engineering | Data reliability | Tracking gaps, data-quality issues |

### RACI

| Activity | Analyst | Product | CRM | Marketing | Leadership |
|---|---|---|---|---|---|
| Metric definitions | R | C | C | C | A |
| Data cleaning and model | R/A | I | I | I | I |
| Funnel and retention analysis | R/A | C | C | C | I |
| Dashboard | R/A | C | C | C | I |
| Recommendations | R | C | C | C | A |

R = Responsible, A = Accountable, C = Consulted, I = Informed.

## 8. Key Definitions and Metric Dictionary

Every metric in this project must follow these definitions. Any change requires a version update.

| Term | Definition |
|---|---|
| User | Distinct `user_pseudo_id` (a device/browser identifier, not a verified person) |
| New user | User with a `first_visit` event in the window and no event on an earlier day (257,299 users). Users with no `first_visit` (about 12,840) and 15 users with earlier activity are excluded. |
| Cohort week | Sunday-start week of first visit |
| Signup | Not observable in this dataset. `first_visit` is the cohort start. No signup event is invented. |
| Session | Distinct (`user_pseudo_id`, `ga_session_id`) |
| Funnel cohort | New users with first visit on or before 24 Jan 2021 (238,636), so every user has 7 full days of follow-up |
| Funnel, reach-based (primary) | A user counts for a stage if the event happens at any time within 7 days of first visit. Stages: view_item, add_to_cart, begin_checkout, purchase. Used for channel and device comparisons. |
| Funnel, strict sequential (sensitivity) | Stages must occur in order within 7 days. Reported from SQL as a lower bound, because add_to_cart looks under-recorded. |
| Stage conversion / drop-off | Next stage ÷ previous stage; drop-off = 100% minus conversion. Cart-to-checkout is reported as a range. |
| Valid order | Purchase with a real transaction ID (not null, not "(not set)"), revenue above 0, one row per order_id + user_id (earliest event kept) |
| Return (retention, primary) | `session_start` on exactly day N after first visit, using UTC calendar dates. A shopping-event return is reported as secondary. |
| Eligible cohort (Day N) | Per user: first visit + N days on or before 31 Jan 2021. Heatmap: a cohort week is shown only if every user in it has had N days. |
| Revenue | Sum of valid order value in USD. Revenue 7d = first 7 days after first visit. Observed revenue, not lifetime value. |
| AOV | Revenue ÷ valid orders |
| Revenue per acquired user | Revenue 7d ÷ funnel cohort users |
| Repeat purchase rate | Buyers with more than one valid order within 30 days ÷ buyers, for users with first visit on or before 1 Jan 2021 |
| Acquisition channel | Group from each user's earliest source and medium: Organic Search, Direct, Paid Search, Referral, Store referral (own domain), Unclassified (obfuscated), Data deleted / other |

## 9. Data Requirements

### 9.1 Data source

Google Merchandise Store GA4 sample: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, event export data from 1 Nov 2020 to 31 Jan 2021. Documentation: developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset.

### 9.2 Target data model

| Table | Grain (one row represents) | Key fields |
|---|---|---|
| users | One user | user_id, first_visit_date, acquisition source/medium, device_type |
| events | One meaningful event | event_key, user_id, event_timestamp, event_name, session_id |
| orders | One valid transaction | order_id, user_id, order_date, order_value |

Primary keys on user_id, event_key and order_key (order_id + user_id, because 15 order IDs are reused by different users). Foreign keys from events and orders to users where feasible.

### 9.3 Known limitations (must be stated in the README)

- Data is obfuscated, with placeholder values and limited internal consistency
- The window is three months, so Day 30 retention exists only for early cohorts and rests on very few returning users; long-term retention cannot be studied
- The window spans the holiday season. Differences between months or cohort weeks cannot be separated from seasonality, and there is no earlier year to compare
- User IDs are device/browser based; one person may appear as several users
- No signup, customer identity or cost data, so no ROI, margin or lifetime value analysis
- About 30.6% of users have an obfuscated source; 18% cannot be assigned to a channel
- add_to_cart looks under-recorded, so strict sequential funnel rates understate conversion
- Order IDs include placeholders and repeats; 242 positive-revenue purchases without a usable ID are excluded
- Results describe new users in the window, not all store customers (about 20% of purchasing users had no first_visit in the window)
- Not comparable with the Google Analytics demo account

## 10. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR1 | Build users, events and orders tables from raw GA4 events using documented SQL | Must |
| FR2 | Calculate user-based funnel stage counts, conversion and drop-off | Must |
| FR3 | Segment the funnel by device category and acquisition channel | Must |
| FR4 | Calculate Day 1, 7 and 30 retention by weekly cohort, excluding ineligible cohorts | Must |
| FR5 | Calculate retention by acquisition channel | Must |
| FR6 | Calculate revenue, AOV, revenue per acquired user and repeat purchase rate by cohort and channel | Must |
| FR7 | Recalculate selected metrics independently in Python and reconcile with SQL | Must |
| FR8 | Test whether conversion or retention differences are statistically meaningful (confidence intervals or tests), with sample sizes shown | Should |
| FR9 | Assess whether tracking gaps could explain drop-off (events per day, missing stages) | Must |
| FR10 | Produce an A/B test proposal | Must |

## 11. Data Quality Requirements

| ID | Check | Treatment |
|---|---|---|
| DQ1 | Duplicate events (same key) | Investigate; remove only if confirmed duplicate records |
| DQ2 | Missing or placeholder user IDs, timestamps | Quantify; exclude with documentation |
| DQ3 | Purchase events with missing or "(not set)" transaction IDs | Quantify gap versus valid orders; document |
| DQ4 | Duplicate transaction IDs | Deduplicate; document revenue effect |
| DQ5 | Zero, null or negative order values | Exclude from revenue; document |
| DQ6 | Users without a `first_visit` event | Exclude from new-user cohorts; document |
| DQ7 | Daily event volume anomalies (possible export gaps) | Flag affected dates |
| DQ8 | Orders linked to unknown users | Quantify and document |

Output: a data-quality report stating what was found, what was corrected and what limitations remain.

## 12. Dashboard Requirements (Power BI)

| Page | Content | Business question answered |
|---|---|---|
| 1. Executive overview | Total new users, user-to-purchase conversion, revenue, retention headline metrics, period comparison | BQ6, BQ7 |
| 2. Conversion funnel | Users per stage, stage conversion, drop-off %, filters for device, channel and date | BQ1–BQ3 |
| 3. Retention | Cohort heatmap, Day 1/7/30 retention, channel breakdown | BQ4, BQ5 |
| 4. Revenue and segments | Revenue trend, AOV, repeat purchase rate, channel comparison | BQ6 |

Standards: metric definitions visible in the report, date filters, drill-downs where useful, a stated data window, and no visual that does not answer a specific business question. Small-sample segments must be flagged.

## 13. Deliverables

1. GitHub repository: SQL scripts, Python notebook, README
2. Data dictionary, metric dictionary and data-quality report
3. Four-page Power BI dashboard with screenshots
4. Two-page case study with findings, recommendation and A/B test proposal
5. AI-validation example: at least one AI-drafted query independently verified, with the error found (if any) and the corrected query documented
6. Short video walkthrough

## 14. Acceptance Criteria

The project is complete when:

- Every metric follows Section 8 and is reproducible from the repository
- SQL and Python results for the selected metrics reconcile, and any discrepancies are explained
- Ineligible cohorts are excluded from retention metrics
- Limitations in Section 9.3 are stated in the README and case study
- Each recommendation links to specific evidence and states what is correlation versus causation
- The A/B proposal defines hypothesis, population, primary and guardrail metrics, and duration
- A reviewer can follow the repository and reproduce the key results

## 15. Assumptions, Constraints and Risks

### Assumptions

- first_visit is a valid proxy for cohort start (only 15 of 257,314 users have activity on an earlier day)
- A 7-day window is appropriate as the primary window (78.86% of first orders fall within 7 days; it is a lower bound)
- Channel grouping can be derived from each user's earliest recorded source and medium; these fields are not verified as first-touch attribution

### Constraints

- Three-month window; obfuscated data; no cost or customer identity data
- BigQuery free-tier query limits

### Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Obfuscation causes inconsistent fields | Metrics may be unreliable | Document; test internal consistency; avoid over-interpreting |
| Small samples after segmenting | Misleading differences | Show counts and confidence intervals; flag small segments |
| Holiday seasonality | Misattributing a seasonal effect | State as a limitation; compare periods cautiously |
| First-touch channel misclassification | Wrong channel conclusions | Document grouping rules; sensitivity check |
| AI-drafted SQL errors | Wrong metrics | Independent Python reconciliation |
| Confidential data sent to AI | Privacy issue | Public sample data only; no confidential data in prompts |

## 16. Timeline

| Week | Activities | Output |
|---|---|---|
| 1 | Finalise BRD and definitions; extract data; quality checks | Data-quality report, metric dictionary |
| 2 | Relational model; funnel and retention SQL | SQL scripts |
| 3 | Python verification; statistical checks; AI-validation example | Notebook, validation log |
| 4 | Power BI dashboard; case study; A/B proposal; README; video | Final deliverables |

## 17. Open Questions

| # | Question | Owner | Status |
|---|---|---|---|
| 1 | Is 7 days the right conversion window? | Analyst | Resolved: 78.86% of first orders occur within 7 days and 96.19% within 30. Kept 7 days as primary, 30 days as sensitivity. |
| 2 | How should channels be grouped? | Analyst | Resolved: seven groups (see Section 8) |
| 3 | Should session_start be part of the funnel? | Analyst | Resolved: not a funnel stage; used as the retention signal |
| 4 | Why does add_to_cart look under-recorded? | Analyst / engineering | Open: cause unknown (buy-now path, adding from a list, or a tracking gap) |
| 5 | What explains lower retention for December cohorts? | Analyst | Open: season, traffic mix, promotions and tracking cannot be separated in this data |

## 18. Sign-off

| Role | Name | Decision | Date |
|---|---|---|---|
| Business sponsor | [Role-played] | Pending | |
| Product | [Role-played] | Pending | |
| CRM | [Role-played] | Pending | |
| Marketing | [Role-played] | Pending | |

## 19. Revision summary (version 0.2)

Version 0.2 changes six definitions and resolves three of the open questions, each on evidence from the analysis. Sign-off is still pending.

| Area | Version 0.1 | Version 0.2 | Evidence |
|---|---|---|---|
| Retention return | Shopping event only | `session_start` is primary; shopping event is secondary | Only about 21% of users view an item, so the shopping-only definition measured shopping, not coming back. Day 1: 4.21% (session) vs 0.96% (shopping) |
| Funnel | Strict sequential, user-based | Reach-based is primary; strict sequential is a sensitivity | 3,175 of 7,231 checkout users (43.9%) have no add_to_cart event. Overall conversion 1.02% reach-based vs 0.71% strict |
| Conversion window | 7 days, assumed | 7 days kept as primary; 30 days as sensitivity | 62.89% of first orders within 24h, 78.86% within 7 days, 96.19% within 30 days |
| Valid order | Non-null ID, deduplicated, revenue above 0 | Real ID (not "(not set)"), revenue above 0, key = order_id + user_id | 883 "(not set)" and 23 null IDs among 5,692 purchase events; 15 IDs reused by different users |
| Channel grouping | Open question | Seven groups defined | 30.6% of users have source "\<Other\>"; 18% cannot be assigned to a channel |
| New-user population | Users with a first_visit | Also excludes 15 users with earlier activity (257,299) | Orders from these users stay in the orders table but are outside user-level measures |
| Revenue and repeat windows | Not specified | Revenue 7d on the funnel cohort; repeat rate over 30 days for first visits on or before 1 Jan 2021 | Equal follow-up for every user |
| Statistical testing | Confidence intervals or tests | Wilson intervals, Holm correction across nine comparisons, bootstrap for AOV | Only the November vs mid/late December retention differences stayed significant |

The full metric and table definitions are in the metric and data dictionary (`docs/metric_and_data_dictionary.md`). The evidence trail is in the data quality log (`docs/data_quality_log.md`).

## Appendix A. Tailoring the Story for Amazon and H&M Interviews

The analysis stays identical. Only the framing changes.

| | Amazon framing | H&M framing |
|---|---|---|
| Business context | Marketplace/retail growth and conversion | Omnichannel fashion retail, online customer base |
| Lead question | Where do we lose users on the path to purchase, and what would we test? | Which customer cohorts and channels return, and which are worth CRM investment? |
| Stakeholder emphasis | Product, growth, marketing analytics | CRM, marketing, e-commerce |
| Strongest metrics | Funnel conversion, guardrail metrics, A/B design | Retention, repeat purchase, revenue per acquired user |
| Interview angle | Metric ownership, SQL correctness, experiment design | Customer value, segmentation, business recommendations |

## Appendix B. Glossary

- **Cohort:** a group of users sharing a starting characteristic, here the week of first visit.
- **Guardrail metric:** a metric monitored in an experiment to make sure a change does not cause harm elsewhere.
- **Grain:** what one row of a table represents.
- **Obfuscated data:** data altered so it cannot be traced to real users, which can reduce consistency.
