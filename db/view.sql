-- 	Представление с вычисляемыми полями
-- 	Вычисляет итоговую стоимость чека через умножение цены товара на количество и последующее суммирование.
CREATE OR REPLACE VIEW receipt_total  AS
    SELECT r.*, summ.total_price
    FROM receipt AS r
    INNER JOIN(
    SELECT receipt_id,(SUM(product_price * product_count)) AS total_price
    FROM receipt_items
    GROUP BY(receipt_id)
    ) AS summ
    USING(receipt_id);
SELECT *
FROM receipt_total;




-- 	Представление для безопасной отдачи данных
-- 	Исключает удалённые чеки и выводит только идентификатор пользователя, дату и сумму расходов, скрывая остальные технические поля.
CREATE OR REPLACE VIEW daily_expenses AS
    SELECT user_id,date, SUM(total_price) AS daily_consumption
    FROM receipt_total AS rt
    WHERE deleted_at IS NULL
    GROUP BY (user_id,date);


SELECT *
FROM daily_expenses;


-- 	Аналитический отчёт (JOIN 3+ таблиц)
-- 	Объединяет Receipt_items, Receipt и Product_category для расчёта расходов по категориям.
CREATE OR REPLACE VIEW  category_expenses AS(
    SELECT  r.user_id, pc.product_category_name,pc.product_category_id, SUM(ri.product_price * ri.product_count) AS Category_total
    FROM receipt_items AS ri
    INNER JOIN receipt AS r 
    USING(receipt_id)
    INNER JOIN product_category AS pc 
    USING(product_category_id)
    WHERE r.deleted_at IS NULL
    GROUP BY(pc.product_category_id,user_id)
);
SELECT *
FROM category_expenses;

-- 	Агрегирующее представление
-- 	Группирует расходы по пользователю, году и месяцу с помощью GROUP BY и SUM.
CREATE OR REPLACE VIEW monthly_expenses AS (
    SELECT user_id,EXTRACT(YEAR FROM date) AS year,EXTRACT(MONTH FROM date) AS month,SUM(daily_consumption) AS month_amount
    FROM daily_expenses
    GROUP BY(user_id,year,month)
);


SELECT * 
FROM monthly_expenses;


-- 	Представление с комплексной фильтрацией
-- 	Одновременно проверяет текущий год, месяц и отсутствие отметки об удалении чека.
CREATE OR REPLACE VIEW current_month_receipts AS (
    SELECT receipt_id, EXTRACT(YEAR FROM date) AS year, EXTRACT(MONTH FROM date),total_price,user_id
    FROM receipt_total
    WHERE deleted_at IS NULL AND EXTRACT(YEAR FROM date) = EXTRACT(YEAR FROM NOW()) AND EXTRACT(MONTH FROM date) = EXTRACT(MONTH FROM NOW()) 
);

SELECT *
FROM current_month_receipts;