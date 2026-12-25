-- Только для тестовой базы. Скрипт удаляет все существующие данные приложения.
TRUNCATE Shops, Files, Product_category, Product, Monthly_payment_category, Users, Month_plans, Monthly_consumption, Monthly_payment, Receipt, Receipt_story, Receipt_items_old, Receipt_items, Transactions, Category_plan,sessions RESTART IDENTITY;
--Shops
INSERT INTO Shops(shop_adress,shop_category)
VALUES('ул. Академика Парина, 22', 'products');

--Files
INSERT INTO files(file_name,file_link,date_loaded)
VALUES('pokupki.csv','examples/pokupki.csv', NOW());
--Product_category
INSERT INTO Product_category(product_category_name,description,is_active)
VALUES('продукты','продукты питания',TRUE);

-- Users
INSERT INTO users(user_name,user_surname, birth,user_login,role,user_password_hash)
VALUES('Иван','Тестов', '2000-12-10','zloy','User','$argon2id$v=19$m=65536,t=3,p=4$tWNEfG4CXhE2e52xfH6BJw$KLBRpr94/lwkArGS+/rOLy8K7YnJLRo1TXH5VRjUTBY');
INSERT INTO users(user_name,user_surname, birth,user_login,role,user_password_hash)
VALUES('Анна','Примерова', '2000-12-10','prepod','Admin','$argon2id$v=19$m=65536,t=3,p=4$6rtwt33shPnPEuNMN/feSA$SsSNwgwn3e8pYxeITIRUGONYM+uPkdKHYIOTTgRZqAo');
--sessions
-- INSERT INTO Sessions
-- VALUES

--Receipt
INSERT INTO Receipt(date,shop_id,amount_position,user_id,file_id)
VALUES(NOW(),1,2,1,1);
--Receipt Items
INSERT INTO Receipt_items(receipt_id,product_name, product_price,product_count,product_category_id,date_payment)
VALUES(1,'хлеб','50',1,1,NOW());
INSERT INTO Receipt_items(receipt_id,product_name, product_price,product_count,product_category_id,date_payment)
VALUES(1,'молоко','80',1,1,NOW());

--Transations
INSERT INTO Transactions(payment_method,valute,payment_amount,date_payment,receipt_id)
VALUES('CARD','RUB','130',NOW(),1);

SELECT user_id, user_login, role FROM users;

SELECT *
FROM shops;

SELECT *
FROM files;

SELECT *
FROM receipt
WHERE receipt_id = 1;

SELECT *
FROM receipt_items;


SELECT *
FROM transactions;

-- TRUNCATE Shops, Files, Product_category, Product, Monthly_payment_category, Users, Month_plans, Monthly_consumption, Monthly_payment, Receipt, Receipt_story, Receipt_items_old, Receipt_items, Transactions, Category_plan RESTART IDENTITY;
