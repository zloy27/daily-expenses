CREATE TABLE Shops (
    shop_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY ,
    shop_adress text,
    shop_category text,
    shop_name text
);
CREATE TABLE Files (
    file_id int PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    file_name text,
    file_link text,
    date_loaded TIMESTAMP
);

CREATE TABLE Product_category (
    product_category_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    product_category_name varchar(80) NOT NULL UNIQUE,
    description text,
    is_active BOOLEAN DEFAULT TRUE NOT NULL

);

CREATE TABLE Product(
    product_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    product_name text,
    product_price NUMERIC(50,2) NOT NULL,
    valute text,
    CHECK (product_price>0) 
);

CREATE TABLE Monthly_payment_category(
    category_id int PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    category_name text,
    description text
);

CREATE TABLE Users(
    user_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_name text,
    user_surname text,
    birth date,
    user_login varchar(64) UNIQUE NOT NULL,
    role text  NOT NULL ,
    user_password_hash text  NOT NULL,
    CHECK (role IN ('User', 'Admin'))
);

CREATE TABLE Sessions(
    Session_id integer PRIMARY KEY NOT NULL GENERATED ALWAYS AS IDENTITY,
    Session_token text NOT NULL UNIQUE,
    User_id integer NOT NULL REFERENCES Users(user_id),
    created_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    CHECK (created_at < expires_at )
);

CREATE TABLE Month_plans(
    month_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id integer REFERENCES Users(user_id) NOT NULL,
    budget NUMERIC(50,2) NOT NULL,
    month_name text,
    period date NOT NULL,
    CHECK (budget >0),
    UNIQUE(period, user_id),
    CHECK (EXTRACT(DAY FROM period) = 1)
);
CREATE TABLE Monthly_consumption(
    user_id integer NOT NULL REFERENCES Users(user_id),
    month_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    month_amount NUMERIC(50,2),
    month_year smallint,
    month_num smallint,
    date_closed TIMESTAMP,
    CHECK (month_num >0 AND month_num <13),
    CHECK (month_amount>=0)
);

CREATE TABLE Monthly_payment(
    user_id integer REFERENCES Users(user_id) NOT NULL,
    payment_cost NUMERIC(50,2) NOT NULL,
    valute text,
    category_id integer REFERENCES Monthly_payment_category(category_id),
    payment_id integer  PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    payment_name text,
    date_payment integer NOT NULL,
    CHECK (32 > date_payment AND date_payment>0),
    CHECK (payment_cost >0)
);



CREATE TABLE Receipt(
    receipt_id integer PRIMARY KEY NOT NULL GENERATED ALWAYS AS IDENTITY,
    date date NOT NULL,
    shop_id integer REFERENCES Shops(shop_id) ON DELETE NO ACTION,
    amount_position integer NOT NULL,
    user_id integer NOT NULL REFERENCES Users(user_id) ON DELETE NO ACTION,
    file_id integer REFERENCES Files(file_id) ON DELETE NO ACTION UNIQUE,
    deleted_at TIMESTAMP  DEFAULT NULL,
    CHECK (amount_position >0)

);
CREATE TABLE Receipt_story(
    id_old_receipt integer NOT NULL REFERENCES Receipt(receipt_id) ,
    copy_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    amount_position integer,
    user_id int,
    transactions_id int,
    payment_method text,
    version integer,
    purchase_date date,
    shop_id integer
    
);

CREATE TABLE Receipt_items_old(
    id_old_receipt integer,
    product_name text,
    product_id integer,
    product_price NUMERIC(50,2),
    product_count integer,
    product_category_id integer,
    date_payment TIMESTAMP,
    date_changed TIMESTAMP,
    copy_id integer NOT NULL REFERENCES Receipt_story(copy_id),
    id_position integer PRIMARY KEY NOT NULL GENERATED ALWAYS AS IDENTITY,
    CHECK (product_count >0),
    CHECK (product_price >0)
    


);

CREATE TABLE Receipt_items(
    receipt_id integer REFERENCES Receipt (receipt_id) ON DELETE NO ACTION NOT NULL,
    position_id int PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    product_name text NOT NULL,
    product_id int REFERENCES Product(product_id) ,
    product_price NUMERIC(50,2) NOT NULL,
    product_count int NOT NULL CHECK (product_count >0),
    product_category_id int NOT NULL REFERENCES Product_category(product_category_id),
    date_payment TIMESTAMP,
    CHECK (product_price>0)
);

CREATE TABLE Transactions(
    transactions_id integer PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    payment_method text,
    valute text,
    payment_amount NUMERIC(50,2) NOT NULL,
    date_payment TIMESTAMP,
    receipt_id integer REFERENCES Receipt(receipt_id) ON DELETE NO ACTION NOT NULL UNIQUE,
    CHECK (payment_amount >0)
);

CREATE TABLE Category_plan (
    id_category integer REFERENCES Product_category(product_category_id) ON DELETE NO ACTION NOT NULL ,
    budget NUMERIC(50,2) NOT NULL,
    id_month integer REFERENCES Month_plans(month_id) ON DELETE NO ACTION NOT NULL ,
    valute text,
    category_plan_id integer PRIMARY KEY NOT NULL GENERATED ALWAYS AS IDENTITY,
    UNIQUE(id_month,id_category),
    CHECK (budget > 0)

);
CREATE INDEX active_receipts ON receipt(user_id,date DESC) WHERE deleted_at IS NULL;
CREATE INDEX receipt_lines ON receipt_items(receipt_id);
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





-- 	Представление для безопасной отдачи данных
-- 	Исключает удалённые чеки и выводит только идентификатор пользователя, дату и сумму расходов, скрывая остальные технические поля.
CREATE OR REPLACE VIEW daily_expenses AS
    SELECT user_id,date, SUM(total_price) AS daily_consumption
    FROM receipt_total AS rt
    WHERE deleted_at IS NULL
    GROUP BY (user_id,date);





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


-- 	Агрегирующее представление
-- 	Группирует расходы по пользователю, году и месяцу с помощью GROUP BY и SUM.
CREATE OR REPLACE VIEW monthly_expenses AS (
    SELECT user_id,EXTRACT(YEAR FROM date) AS year,EXTRACT(MONTH FROM date) AS month,SUM(daily_consumption) AS month_amount
    FROM daily_expenses
    GROUP BY(user_id,year,month)
);





-- 	Представление с комплексной фильтрацией
-- 	Одновременно проверяет текущий год, месяц и отсутствие отметки об удалении чека.
CREATE OR REPLACE VIEW current_month_receipts AS (
    SELECT receipt_id, EXTRACT(YEAR FROM date) AS year, EXTRACT(MONTH FROM date) AS month,total_price,user_id
    FROM receipt_total
    WHERE deleted_at IS NULL AND EXTRACT(YEAR FROM date) = EXTRACT(YEAR FROM NOW()) AND EXTRACT(MONTH FROM date) = EXTRACT(MONTH FROM NOW()) 
);

-- Снимок перед изменением или мягким удалением.
CREATE FUNCTION archive_receipt() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE snapshot_id int;
BEGIN
 IF TG_OP <> 'UPDATE' OR OLD.deleted_at IS NOT NULL OR NEW.user_id<>OLD.user_id THEN
  RAISE EXCEPTION 'Нельзя изменить удалённый чек или сменить владельца';
 END IF;
 INSERT INTO receipt_story(id_old_receipt,amount_position,user_id,transactions_id,payment_method,version,purchase_date,shop_id)
 SELECT OLD.receipt_id,OLD.amount_position,OLD.user_id,t.transactions_id,t.payment_method,
   1+(SELECT count(*) FROM receipt_story WHERE id_old_receipt=OLD.receipt_id),OLD.date,OLD.shop_id
 FROM (SELECT 1) x LEFT JOIN transactions t ON t.receipt_id=OLD.receipt_id
 RETURNING copy_id INTO snapshot_id;
 INSERT INTO receipt_items_old(id_old_receipt,product_name,product_id,product_price,product_count,product_category_id,date_payment,date_changed,copy_id)
 SELECT receipt_id,product_name,product_id,product_price,product_count,product_category_id,date_payment,now(),snapshot_id
 FROM receipt_items WHERE receipt_id=OLD.receipt_id;
 RETURN NEW;
END $$;
CREATE TRIGGER save_history BEFORE UPDATE ON receipt FOR EACH ROW EXECUTE FUNCTION archive_receipt();

CREATE FUNCTION write_items(rid int, purchased date, goods jsonb) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 INSERT INTO receipt_items(receipt_id,product_name,product_price,product_count,product_category_id,date_payment)
 SELECT rid,nullif(trim(i.product_name),''),i.product_price,i.product_count,c.product_category_id,purchased
 FROM jsonb_to_recordset(goods) i(product_name text,product_price numeric,product_count int,product_category_id int)
 LEFT JOIN product_category c ON c.product_category_id=i.product_category_id AND c.is_active;
 UPDATE transactions SET payment_amount=(SELECT total_price FROM receipt_total WHERE receipt_id=rid),
 date_payment=purchased WHERE receipt_id=rid;
END $$;

CREATE FUNCTION add_receipt(owner_id int,purchased date,goods jsonb,source_name text DEFAULT NULL)
RETURNS int LANGUAGE plpgsql AS $$
DECLARE rid int; fid int;
BEGIN
 IF owner_id IS NULL OR purchased IS NULL OR coalesce(jsonb_array_length(goods),0)=0 THEN
  RAISE EXCEPTION 'Укажите дату, пользователя и товары';
 END IF;
 IF source_name IS NOT NULL THEN
  INSERT INTO files(file_name,date_loaded) VALUES(source_name,now()) RETURNING file_id INTO fid;
 END IF;
 INSERT INTO receipt(user_id,date,amount_position,file_id) VALUES(owner_id,purchased,jsonb_array_length(goods),fid)
 RETURNING receipt_id INTO rid;
 PERFORM write_items(rid,purchased,goods);
 RETURN rid;
EXCEPTION WHEN integrity_constraint_violation THEN
 RAISE EXCEPTION 'Проверьте категорию, цену и количество товара';
END $$;

CREATE FUNCTION edit_receipt(owner_id int,rid int,purchased date,goods jsonb)
RETURNS SETOF receipt LANGUAGE plpgsql AS $$
BEGIN
 IF purchased IS NULL OR coalesce(jsonb_array_length(goods),0)=0 THEN
  RAISE EXCEPTION 'Укажите дату и товары';
 END IF;
 RETURN QUERY UPDATE receipt SET date=purchased,amount_position=jsonb_array_length(goods)
 WHERE receipt_id=rid AND user_id=owner_id AND deleted_at IS NULL RETURNING *;
 IF NOT FOUND THEN RETURN; END IF;
 DELETE FROM receipt_items WHERE receipt_id=rid;
 PERFORM write_items(rid,purchased,goods);
END $$;


