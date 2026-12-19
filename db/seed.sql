-- Только для пустой учебной базы. Хеши задаёт seed.py.
INSERT INTO product_category(product_category_name,description)
 SELECT name,'Расходы на '||lower(name) FROM unnest(ARRAY['Продукты','Транспорт','Дом','Здоровье','Досуг','Связь','Образование','Спорт','Одежда','Кафе']) name;
INSERT INTO users(user_name,user_surname,birth,user_login,role,user_password_hash)
 SELECT (ARRAY['Иван','Мария','Илья','Алиса','Анна','Олег','Пётр','Вера','Юлия','Лев'])[n],
 'Тест','2000-01-01'::date+n,'demo'||n,CASE WHEN n=10 THEN 'Admin' ELSE 'User' END,
 CASE WHEN n=10 THEN %(admin)s ELSE %(demo)s END FROM generate_series(1,10)n;
INSERT INTO shops(shop_name,shop_adress,shop_category)
 SELECT 'Магазин №'||n,'ул. Мира, '||n,'Розница' FROM generate_series(1,10)n;
INSERT INTO product(product_name,product_price,valute)
 SELECT name,price,'RUB' FROM (VALUES ('Молоко',89),('Билет',45),('Лампа',310),('Витамины',540),('Кино',420),('Интернет',650),('Книга',890),('Бассейн',400),('Шарф',1200),('Кофе',190)) t(name,price);
INSERT INTO monthly_payment_category(category_name,description)
 SELECT product_category_name,'Ежемесячные расходы' FROM product_category;
INSERT INTO monthly_payment(user_id,payment_cost,valute,category_id,payment_name,date_payment)
 SELECT user_id,650,'RUB',6,'Домашний интернет',10 FROM users;
INSERT INTO month_plans(user_id,budget,period) SELECT user_id,30000,date_trunc('month',current_date) FROM users;
INSERT INTO category_plan(id_category,budget,id_month,valute) SELECT 1,9000,month_id,'RUB' FROM month_plans;
DO $$
DECLARE n int; rid int; goods jsonb; uid int; day date;
BEGIN
 FOR n IN 1..36 LOOP
  uid:=CASE WHEN n<=26 THEN 1 ELSE n-26 END;
  day:=current_date-(n-1);
  SELECT jsonb_agg(jsonb_build_object('product_name',product_name,'product_price',product_price,
   'product_count',1,'product_category_id',product_id)) INTO goods FROM product WHERE product_id=1+n%%10;
  rid:=add_receipt(uid,day,goods,case when n<=10 then 'check-'||n||'.csv' end);
  INSERT INTO transactions(payment_method,valute,payment_amount,date_payment,receipt_id)
   SELECT 'Карта','RUB',total_price,day,rid FROM receipt_total WHERE receipt_id=rid;
  IF n<=10 THEN
    PERFORM edit_receipt(uid,rid,day,goods||'[{"product_name":"Хлеб","product_price":50,"product_count":1,"product_category_id":1}]'::jsonb);
  END IF;
 END LOOP;
END $$;
INSERT INTO monthly_consumption(user_id,month_amount,month_year,month_num,date_closed)
 SELECT user_id,month_amount,year,month,now() FROM monthly_expenses;
INSERT INTO sessions(session_token,user_id,created_at,expires_at)
 SELECT 'expired-demo-'||user_id,user_id,now()-interval '10 days',now()-interval '3 days' FROM users;
