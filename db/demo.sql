SELECT receipt_id, user_id, total_price FROM receipt_total ORDER BY 1, 2 LIMIT 2;
SELECT user_id, date, daily_consumption FROM daily_expenses ORDER BY 1, 2 LIMIT 2;
SELECT user_id, product_category_name, category_total FROM category_expenses ORDER BY 1, 2 LIMIT 2;
SELECT user_id, year, month, month_amount FROM monthly_expenses ORDER BY 1, 2 LIMIT 2;
SELECT receipt_id, user_id, total_price FROM current_month_receipts ORDER BY 1, 2 LIMIT 2;