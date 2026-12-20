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
    product_category_name text,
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
    user_login text UNIQUE NOT NULL,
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