# Metric Dictionary and Data Dictionary

**E-commerce Funnel, Conversion & Retention Analytics (Google Merchandise Store GA4 sample)**

Prepared by: Manisha Marndi | Version 1.0 | 7 Dec 2026 | Analysis window: 1 Nov 2020 – 31 Jan 2021

> **Portfolio disclosure:** This is a portfolio project on the public, obfuscated Google Merchandise Store GA4 sample dataset. Findings describe this sample, not real company performance. All values below were checked against SQL (BigQuery), an independent Pandas calculation, or both, as noted in the project's data quality log.

## 1. How to read this document

- **Part A** defines every metric: what it means, how it is calculated, who is eligible, the validated value, and what it cannot be used to claim.
- **Part B** documents the data: the source, each table's grain and columns, and the data quality rules applied.
- **Part C** maps each Power BI measure to its definition.
- Any change to a definition needs a new version of this document.

## Part A. Metric dictionary

### A1. Population and cohort definitions

| Term | Definition | Value |
|---|---|---|
| User | A distinct `user_pseudo_id`. This is a browser/device identifier, not a verified person. One person on two devices counts twice. | 270,154 in the raw window |
| New user | A user with a `first_visit` event in the window and no event on an earlier day. Users with no `first_visit` (likely first seen before 1 Nov 2020) and 15 users with earlier activity are excluded. | 257,299 |
| Cohort start | The earliest `first_visit` timestamp per user. The dataset has no signup event, so `first_visit` stands in for signup. No signup is invented. | n/a |
| Cohort week | Week of first visit, starting on Sunday (1 Nov 2020 is a Sunday). | 14 weeks |
| Funnel cohort | New users whose first visit is on or before 24 Jan 2021, so every user has a full 7 days of follow-up. | 238,636 |
| Acquisition channel | Group derived from each user's earliest recorded source and medium (rules in A2). | 7 groups |

### A2. Channel grouping rules

Rules are applied in this order. The first matching rule wins.

| Order | Channel group | Rule | Users (all 257,314 users with a first_visit) |
|---|---|---|---|
| 1 | Data deleted / other | Source or medium is "(data deleted)" | 89 together with rule 8 |
| 2 | Direct | Source "(direct)" and medium "(none)" | 61,335 |
| 3 | Organic Search | Medium "organic" | 98,720 |
| 4 | Paid Search | Medium "cpc" | 14,094 |
| 5 | Store referral (own domain) | Medium "referral" and source starts with "shop.googlemerchandisestore" | 12,775 |
| 6 | Referral | Medium "referral" (any other source) | 23,902 |
| 7 | Unclassified (obfuscated) | Source "\<Other\>" and medium "\<Other\>" | 46,399 |
| 8 | Data deleted / other | Anything else | included in the 89 above |

**Limits:** about 30.6% of users have the placeholder source "\<Other\>". 18% cannot be assigned to any channel (Unclassified). Channel comparisons are therefore weaker than funnel comparisons. "Store referral" looks like the store's own domain (inferred from the name), so it may not be true acquisition.

### A3. Funnel and conversion metrics

| Metric | Definition | Formula | Eligible population | Validated value | Cannot be used to claim |
|---|---|---|---|---|---|
| Stage reached (reach-based) | User did the event at any time within 7 days of first visit (timestamp window, not calendar days). Stages: view_item, add_to_cart, begin_checkout, purchase (valid order). | Count of funnel cohort users with the event | Funnel cohort | 50,110 / 9,644 / 7,231 / 2,424 (stage order as listed) | That every user passed through the earlier stages (see "add_to_cart under-recorded" below) |
| Stage % of cohort | Share of the whole funnel cohort that reached a stage | Stage users ÷ 238,636 | Funnel cohort | 21.00% / 4.04% / 3.03% / 1.02% | Stage-to-stage conversion |
| Buyers 7d | Users with at least one valid order within 7 days of first visit | Users with orders_7d > 0 | Funnel cohort | 2,424 | Total store buyers |
| Conversion 7d % | Share of the funnel cohort that bought within 7 days | Buyers 7d ÷ funnel cohort users | Funnel cohort | 1.02% (2,424 ÷ 238,636) | Store-wide conversion; it is a lower bound, because about 21% of eventual first orders come after day 7 |
| Strict sequential funnel | Stages must occur in order (view, cart, checkout, purchase), each after the previous one, within 7 days. SQL result only (not in the Power BI reporting table). | Sequential counts | Funnel cohort | 50,110 / 9,641 / 3,512 / 1,703 (0.71% overall) | A true measure of cart abandonment; it undercounts because add_to_cart is under-recorded |
| Stage drop-off | 100% minus stage conversion | 1 − (next stage ÷ previous stage) | Funnel cohort | See project log | A cause for the drop |

**add_to_cart under-recorded:** 3,175 of 7,231 users who began checkout (43.9%) and 709 of 2,424 buyers (29.2%) have no add_to_cart event. Every buyer has a begin_checkout event. Causes (a buy-now path, adding from a list, a tracking gap) are hypotheses, not confirmed. The cart-to-checkout rate is reported as a range (36.4% strict, 42.1% reach-based among cart users).

### A4. Order and revenue metrics

| Metric | Definition | Formula | Eligible population | Validated value | Cannot be used to claim |
|---|---|---|---|---|---|
| Valid order | A purchase with a real transaction ID (not null, not "(not set)"), revenue above 0, one row per order ID + user ID (earliest event kept). | See rules below | New users | 3,542 orders, 3,007 buyers | Every real sale: 242 positive-revenue purchases without a usable ID (14,735 revenue) cannot be deduplicated and are excluded |
| Revenue (all valid orders) | Sum of valid order value, whole window, USD | Sum of order_value | New users | 243,430 | Store revenue; it covers new users only |
| Orders 7d | Valid orders within 7 days of the buyer's first visit | Sum of orders_7d | Funnel cohort | 2,739 | n/a |
| Revenue 7d | Revenue from valid orders within 7 days of first visit | Sum of revenue_7d | Funnel cohort | 185,106 | Total revenue (see the row above) |
| AOV 7d | Average order value | Revenue 7d ÷ Orders 7d | Funnel cohort | 67.58 | Differences between channels (not significant after correction) |
| Revenue per user 7d | Observed revenue per acquired user | Revenue 7d ÷ funnel cohort users | Funnel cohort | 0.776 | Customer lifetime value |
| Repeat rate 30d % | Share of buyers with more than one valid order within 30 days of first visit | Buyers with orders_30d > 1 ÷ buyers with orders_30d ≥ 1 | New users with first visit on or before 1 Jan 2021 | 11.06% (258 ÷ 2,333) | Long-term repeat behaviour; the window is short |

**Valid order rules and what they removed (new users' 4,409 purchase events):**

| Status | Events | Revenue |
|---|---|---|
| No transaction ID | 13 | 735 |
| "(not set)" ID, zero revenue | 380 | 0 |
| "(not set)" ID, positive revenue | 229 | 14,000 |
| Repeat of a valid order | 245 | 16,702 |
| Kept as valid order | 3,542 | 243,430 |

The repeats removed are assumed to be duplicates (same user, revenue and date, milliseconds apart in most cases). 15 order IDs were reused by different users on different dates, so the order key is order ID + user ID. Sensitivity: including the 242 events with positive revenue and no usable ID would raise revenue to about 258,165 (about 6% more).

### A5. Retention metrics

| Metric | Definition | Formula | Eligible population | Validated value |
|---|---|---|---|---|
| Session return (primary) | The user has a `session_start` on the calendar date first_visit + N days (UTC dates, exact day N). | Returned users ÷ eligible users | Per user: first_visit date + N on or before 31 Jan 2021 | D1 4.21% (10,754 ÷ 255,174); D7 0.66% (1,586 ÷ 238,636); D30 0.13% (223 ÷ 170,403) |
| Shopping return (secondary) | The user has a view_item, add_to_cart, begin_checkout or purchase event on day N. | Returned users ÷ eligible users | Same as above | D1 0.96%; D7 0.20%; D30 0.05% (85 users) |
| Heatmap retention (Heat D1/D7/D30 %) | Same return rule, but a cohort week is shown only if every user in it has had N days: week start + 6 + N is on or before 31 Jan 2021. Otherwise blank, never zero. | Returned users ÷ cohort users | Whole cohort weeks | See the weekly table in the project log |

**Eligibility flags in the reporting table:** eligible_d1 (first visit on or before 30 Jan 2021), eligible_d7_and_funnel (on or before 24 Jan 2021), eligible_d30_and_repeat (on or before 1 Jan 2021).

**Why session return is primary:** the first draft of the BRD counted only shopping events as a return. Only about 21% of users ever view an item, so that definition mostly measured shopping, not coming back. `session_start` is an automatically generated event, but it is the closest signal of a new visit.

**Limits:** exact-day retention is the strictest convention (a user returning on day 3 but not day 7 does not count for day 7). Day 30 cells rest on 5 to 75 returning users per week or channel and are not reliable for comparison. Day boundaries use UTC dates. Retention is low everywhere, and no industry benchmark has been verified, so it is not described as good or bad.

### A6. Timing

| Metric | Definition | Result |
|---|---|---|
| Time from first visit to first valid order | Hours between first visit and first order, for new users with first visit on or before 31 Dec 2020 (2,417 buyers) | 62.89% within 24h; 78.86% within 7 days; 96.19% within 30 days |

The 7-day window was kept as the primary window because it keeps more cohorts eligible and is easy to explain. It misses about 21% of eventual first orders, so 7-day conversion is a lower bound.

### A7. Statistical tests used

| Test | Used for | Notes |
|---|---|---|
| Two-proportion z-test with Wilson intervals | Conversion and retention differences between channels, devices and cohort groups | Nine comparisons, chosen after viewing the tables (post hoc) |
| Holm correction | Controls false positives across the nine tests | Only the two cohort-timing tests (November vs mid/late December, Day 1 and Day 7) stayed significant |
| Bootstrap (10,000 resamples, seed 42) | Average order value, Paid Search vs Organic | 95% interval for the difference: −4.87 to +24.38 (includes zero) |

These tests treat each user as independent. Because users are device identifiers, certainty is slightly overstated. Statistical significance does not show cause.

## Part B. Data dictionary

### B1. Source

| Item | Detail |
|---|---|
| Dataset | `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` (Google Merchandise Store GA4 sample) |
| Period | 1 Nov 2020 – 31 Jan 2021 (92 dates) |
| Raw size in window | 4,295,584 events; 270,154 distinct `user_pseudo_id` values |
| Nature | Obfuscated: placeholder values and limited internal consistency. Not comparable with the Google Analytics demo account. |

### B2. Source fields used

| Field | Used for | Note |
|---|---|---|
| `user_pseudo_id` | User identifier | Device/browser based |
| `event_timestamp` | Event time (UTC) | Used for windows and day boundaries |
| `event_date` | Event date | May follow the property's time zone; retention uses the UTC date from `event_timestamp` instead |
| `event_name` | Event type | 17 types exist; 8 are kept (see B3) |
| `event_params` (`ga_session_id`) | Session identifier | Never null for kept events |
| `device.category` | Device | desktop, mobile or tablet |
| `traffic_source.source`, `traffic_source.medium` | Acquisition source and medium | Taken from each user's earliest non-null value. Not verified as first-touch attribution. |
| `ecommerce.transaction_id`, `ecommerce.purchase_revenue_in_usd` | Orders and revenue | Placeholder IDs exist (see A4) |

### B3. Tables built in BigQuery (`ga4_project` dataset)

**users** – grain: one row per user with a `first_visit` (257,314 rows)

| Column | Type | Description |
|---|---|---|
| user_id | STRING | `user_pseudo_id` |
| first_visit_ts | TIMESTAMP | Earliest first_visit timestamp |
| first_visit_date | DATE | Date of first_visit_ts |
| device_category | STRING | Earliest non-null device category |
| acquisition_source | STRING | Earliest non-null source |
| acquisition_medium | STRING | Earliest non-null medium |
| had_earlier_activity | BOOLEAN | True if the user has any event on a day before first_visit (15 users) |

**events** – grain: one row per recorded event, for users in `users` only

| Column | Type | Description |
|---|---|---|
| event_key | STRING | MD5 of user, timestamp, event name and session. Catches only events at the identical microsecond. |
| user_id | STRING | Links to users |
| event_timestamp | TIMESTAMP | UTC |
| event_date | DATE | From the source `event_date` |
| event_name | STRING | first_visit, session_start, view_item, add_to_cart, begin_checkout, add_shipping_info, add_payment_info, purchase |
| session_id | INTEGER | `ga_session_id` |

Row counts: view_item 333,399; session_start 332,219; first_visit 257,462 (147 users have more than one; 65 of them on different dates, earliest used); add_to_cart 50,322; begin_checkout 32,805; add_shipping_info 16,293; add_payment_info 10,651; purchase 4,409. Auto-generated events (page_view, user_engagement, scroll) and click and view_item_list (71 events, barely tracked) are not kept.

**orders** – grain: one row per valid order (3,542 rows)

| Column | Type | Description |
|---|---|---|
| order_key | STRING | order_id + "\|" + user_id (primary key) |
| order_id | STRING | Transaction ID |
| user_id | STRING | Links to users |
| order_ts | TIMESTAMP | Earliest event for the order |
| order_date | DATE | Order date |
| order_value | FLOAT | Revenue in USD |

**users_with_channel** – grain: one row per user (257,314 rows). All columns of `users` plus `channel_group` (rules in A2).

**rpt_user_metrics** – grain: one row per new user (257,299 rows, 19 columns). The single source for Power BI and the Python checks.

| Column | Type | Description |
|---|---|---|
| user_id | STRING | Primary key |
| first_visit_date | DATE | Cohort start date |
| cohort_week | DATE | Sunday-start week of first visit |
| channel_group | STRING | See A2 |
| device_category | STRING | desktop, mobile, tablet |
| eligible_d1 | BOOLEAN | First visit on or before 30 Jan 2021 |
| eligible_d7_and_funnel | BOOLEAN | First visit on or before 24 Jan 2021 |
| eligible_d30_and_repeat | BOOLEAN | First visit on or before 1 Jan 2021 |
| did_view_item_7d | BOOLEAN | view_item within 7 days of first visit |
| did_add_to_cart_7d | BOOLEAN | add_to_cart within 7 days |
| did_begin_checkout_7d | BOOLEAN | begin_checkout within 7 days |
| orders_7d | INTEGER | Valid orders within 7 days |
| revenue_7d | FLOAT | Revenue from those orders (0 if none) |
| orders_30d | INTEGER | Valid orders within 30 days |
| ret_d1_session, ret_d7_session, ret_d30_session | BOOLEAN | Session return on day 1, 7, 30 |
| ret_d1_shopping, ret_d7_shopping | BOOLEAN | Shopping return on day 1, 7 |

### B4. Data quality findings and the rules they led to

| Finding | Evidence | Rule applied |
|---|---|---|
| Placeholder transaction IDs | 883 "(not set)" and 23 null among 5,692 purchase events | Exclude from valid orders |
| Zero revenue | 450 events, all with "(not set)" ID | Exclude |
| Repeated order IDs | 326 IDs, 335 extra events; 15 IDs reused by different users | Key = order ID + user ID; keep earliest |
| Repeated first_visit | 147 users (about 0.06%) | Use earliest |
| Activity before first_visit | 15 users | Flag, exclude from new-user cohorts |
| Users with no first_visit | about 12,840 (270,154 − 257,314) | Exclude from new-user cohorts |
| Source placeholders | 30.6% of users have "\<Other\>" as source | Separate "Unclassified" group |
| Holiday traffic dip | Lowest day 25 Dec 2020 (about 46% of average); no day empty | Flag seasonality as a limitation |
| Orders outside the reporting table | 2 orders, 246 revenue | Keep in `orders`; excluded from user-level measures |

For the full evidence trail, see `docs/data_quality_log.md` in the repository.

## Part C. Power BI measures

| Measure | Definition | Validated value |
|---|---|---|
| Total users | Distinct users in the reporting table | 257,299 |
| Funnel cohort users | Users with eligible_d7_and_funnel | 238,636 |
| Viewed item / Added to cart / Began checkout | Funnel cohort users with the 7-day flag | 50,110 / 9,644 / 7,231 |
| Buyers 7d | Funnel cohort users with orders_7d > 0 | 2,424 |
| Conversion 7d % | Buyers 7d ÷ funnel cohort users | 1.02% |
| Stage users / Stage % of cohort | Switch by stage from the Funnel stages table | See A3 |
| D1 / D7 / D30 retention % | Per-user eligibility, session return | 4.21% / 0.66% / 0.13% |
| D30 returned users | Eligible D30 users with ret_d30_session | 223 |
| Cohort users, Heat D1 / D7 / D30 % | Whole-week eligibility; blank if not enough days | See weekly table |
| Orders 7d, Revenue 7d, AOV 7d, Revenue per user 7d | See A4 | 2,739; 185,106; 67.58; 0.776 |
| Buyers 30d, Repeat buyers 30d, Repeat rate 30d % | See A4 | 2,333; 258; 11.06% |
| Valid orders (all), Revenue (all valid orders) | Read from the `orders` table | 3,542; 243,430 |
| First visit month (column) | Text label of the first visit month (yyyy-MM) | 2020-11, 2020-12, 2021-01 |

The `Funnel stages` table in Power BI is a small stand-alone list of stage names (First visit, View item, Add to cart, Begin checkout, Purchase). It has no relationship to the other tables. The `orders` table relates to `rpt_user_metrics` on user ID (one to many, single direction).

## Version history

| Version | Date | Change |
|---|---|---|
| 1.0 | 7 Dec 2026 | First version, covering all metrics and tables as built and validated |
