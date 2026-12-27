# A/B Test Proposal: Product Entry Points for New Visitors

**E-commerce Funnel, Conversion & Retention Analytics (Google Merchandise Store GA4 sample)**

Prepared by: Manisha Marndi | Draft v0.1 | 27 Dec 2026

> **Portfolio disclosure:** This is a proposed experiment based on a public, obfuscated sample dataset. It is a plan, not evidence that the change will work. No test was run.

## 1. Problem and evidence

The largest losses in the funnel happen before users show any buying behaviour, and they appear in every channel and device.

| Finding | Value | Source |
|---|---|---|
| New users who view at least one item within 7 days | 21.00% (50,110 of 238,636) | Funnel, reach-based |
| Viewers who add to cart | 19.24% (9,644 of 50,110) | Funnel, reach-based |
| New users who buy within 7 days | 1.02% (2,424 of 238,636) | Funnel |
| Conversion by channel | 0.91% to 1.03% | No difference after Holm correction |
| Conversion by device | 0.88% to 1.04% | No difference after Holm correction |

About 79% of new users never view an item. Because channels and devices behave alike, the loss looks site-wide, so the test targets the experience all new visitors share, not a segment.

**What the data cannot say:** why users leave without viewing an item. The analysis shows where users are lost, not what they saw. The treatment below is therefore a hypothesis to test, not a diagnosis.

## 2. Hypothesis

If new visitors are shown clear product entry points (for example a featured or best-selling products block near the top of the landing and category pages), a larger share of them will view at least one product page, because 79% currently leave without doing so.

This proposal fixes the measurement plan. The exact design of the change belongs to the product and design team.

**Suggested pre-work (analysis, not a test):** before finalising the treatment, check which pages new users land on and which page they leave from (using `page_view` events, which this project did not analyse). That would show whether the loss is concentrated on a few pages.

## 3. Population and randomisation

| Item | Definition |
|---|---|
| Eligible population | New users (first visit during the test), all channels and devices |
| Unit of randomisation | The user (`user_pseudo_id`), assigned on first visit |
| Split | 50% control, 50% treatment |
| Exclusions | Internal and test traffic |
| Caveat | A user ID is a device or browser, so one person on two devices can land in different arms. This adds a little noise. |

## 4. Metrics

| Type | Metric | Definition |
|---|---|---|
| **Primary** | View-item rate | Share of new users with at least one `view_item` within 7 days of first visit. Baseline 21.00%. |
| Secondary | Add-to-cart rate among viewers | Reported only after cart tracking is verified (Section 8) |
| Secondary | Begin-checkout rate | Share of new users who reach checkout within 7 days |
| Secondary | Items viewed per user | Depth of browsing |
| **Guardrail** | Purchase conversion (7 days) | Must not fall. Baseline 1.02%. |
| **Guardrail** | Revenue per user (7 days) | Baseline 0.776 USD |
| **Guardrail** | Average order value | Baseline 67.58 USD |
| **Guardrail** | Day 1 return rate | Baseline 4.21% |
| **Guardrail** | Sample ratio | Arms should be close to 50/50. A mismatch signals an assignment problem. |

One primary metric is set in advance, so the test cannot be declared a success by picking the best-looking metric afterwards.

## 5. Sample size and duration

Assumptions: two-sided test, significance level 5%, power 80%, baseline view-item rate 21.00%, about 2,800 new users per day (257,299 users over 92 days in the sample, which includes the holiday season).

| Minimum detectable lift (relative) | Target rate | Users per arm | Total users | Days at 2,800 per day |
|---|---|---|---|---|
| +3% | 21.63% | about 66,300 | about 132,700 | about 47 |
| **+5% (proposed)** | **22.05%** | **about 24,100** | **about 48,100** | **about 17** |
| +10% | 23.10% | about 6,100 | about 12,200 | about 4 |

**Proposed design:** detect a +5% relative lift (21.00% to 22.05%, a gain of about 1 percentage point). Enrol new users for three full weeks, so every day of the week appears three times, then allow 7 more days to complete the 7-day measurement window. Total: about four weeks.

The sample sizes come from the standard two-proportion formula. They are my own calculations and should be re-checked with the team's experiment tool before use.

### Why not test purchase conversion directly?
Conversion is 1.02%, so detecting a +5% relative change (to 1.07%) needs about 624,000 users per arm, around 450 days of traffic at this volume. A purchase-based primary metric is not practical at this traffic level. The view-item rate is a nearer step in the funnel, and it moves fast enough to test.

### What the guardrails can and cannot show
With about 24,100 users per arm, the 95% interval for a difference in purchase conversion is roughly plus or minus 0.18 percentage points, which is about 18% of the 1.02% baseline. The guardrail can only rule out large harm. A small drop in purchases would go undetected, so revenue and conversion should be monitored after any rollout.

## 6. Analysis plan and decision rules

| Item | Plan |
|---|---|
| Test | Two-proportion z-test on the primary metric, with Wilson 95% confidence intervals |
| Timing | One analysis at the planned end date. No stopping early on interim results. |
| Secondary metrics | Holm correction across them |
| Segments (channel, device) | Exploratory only. The earlier analysis found no channel or device differences. |
| Data checks before reading results | Sample ratio check, and daily event counts per arm to confirm tracking worked |

**Decision rule:**
- **Ship** if the primary metric shows a positive lift with a 95% interval above zero, the lift is at least +1 percentage point, and no guardrail shows harm.
- **Do not ship** if the primary lift is not significant, or a guardrail moves in the wrong direction.
- **Extend or redesign** if the result is inconclusive and the interval is too wide to decide.

## 7. Risks and limitations

| Risk | Effect | Mitigation |
|---|---|---|
| Seasonality (the sample covers Black Friday to January) | Traffic mix and behaviour change during the test | Run full weeks, avoid peak sale days, and record the dates |
| Device-based user IDs | Some people see both versions | Accept the noise, and note it in the report |
| Novelty effect | A new block may attract clicks at first and fade | Compare week 1 with week 3 |
| More views, no more purchases | The primary metric improves but sales do not | Monitor guardrails and the checkout rate |
| Cart tracking | add_to_cart looks under-recorded, so cart metrics may be unreliable | See Section 8 |
| Limited power on purchases | Small harm to sales cannot be detected | Monitor after rollout |

## 8. Prerequisite: verify cart tracking

In this data, 3,175 of 7,231 users who began checkout (43.9%) have no add_to_cart event. The cause is unknown (a buy-now path, adding items from a list, or a tracking gap). Before using cart-based metrics in any experiment, the team should confirm which user actions fire the event. Until then, cart rates are reported as secondary and read with care.

## 9. Next ideas if the test does not work

1. Review the landing and exit page analysis from Section 2, and test a change at the page that loses the most users.
2. Test a product-page change aimed at the 80% of viewers who do not add to cart, after the cart event is fixed.
3. Study what Day 1 returners do. They are 4.2% of new users and about 24% of buyers, but that pattern is descriptive and does not show that bringing users back would increase sales.

