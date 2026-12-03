-- Orders whose user is not in the reporting table (the 15 users with earlier activity)
SELECT
  COUNT(*) AS orders_not_in_rpt,
  COUNT(DISTINCT user_id) AS users_not_in_rpt,
  ROUND(SUM(order_value), 2) AS revenue_not_in_rpt
FROM `ga4-funnel-project-515805.ga4_project.orders`
WHERE user_id NOT IN (
  SELECT user_id FROM `ga4-funnel-project-515805.ga4_project.rpt_user_metrics`
)
