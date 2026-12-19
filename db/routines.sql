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

