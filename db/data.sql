--
-- PostgreSQL database dump
--

\restrict fgtqR8hCP2qrrV0O1NAhLsAElfkNwDPcHAOB5FrrOkD244AbzOf9ouGMnlwwdXs

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg13+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg13+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (user_id, user_name, user_surname, birth, user_login, role, user_password_hash) FROM stdin;
1	Иван	Тест	2000-01-02	demo1	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
2	Мария	Тест	2000-01-03	demo2	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
3	Илья	Тест	2000-01-04	demo3	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
4	Алиса	Тест	2000-01-05	demo4	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
5	Анна	Тест	2000-01-06	demo5	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
6	Олег	Тест	2000-01-07	demo6	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
7	Пётр	Тест	2000-01-08	demo7	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
8	Вера	Тест	2000-01-09	demo8	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
9	Юлия	Тест	2000-01-10	demo9	User	$argon2id$v=19$m=65536,t=3,p=4$d85Z47gRagyUuRMM90npOA$6DMqy+WjWMXGuY+FmGvAywAU9RPRRJED+wlWtG4ToJo
10	Лев	Тест	2000-01-11	demo10	Admin	$argon2id$v=19$m=65536,t=3,p=4$GWlfGw2glX+hdmmfMNPlJw$KYqBRRl80Cqm+wLDzY6l7jVetNd5VZsaRRdUz0KkzgA
\.


--
-- Data for Name: month_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.month_plans (month_id, user_id, budget, month_name, period) FROM stdin;
1	1	30000.00	\N	2026-12-01
2	2	30000.00	\N	2026-12-01
3	3	30000.00	\N	2026-12-01
4	4	30000.00	\N	2026-12-01
5	5	30000.00	\N	2026-12-01
6	6	30000.00	\N	2026-12-01
7	7	30000.00	\N	2026-12-01
8	8	30000.00	\N	2026-12-01
9	9	30000.00	\N	2026-12-01
10	10	30000.00	\N	2026-12-01
\.


--
-- Data for Name: product_category; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_category (product_category_id, product_category_name, description, is_active) FROM stdin;
1	Продукты	Расходы на продукты	t
2	Транспорт	Расходы на транспорт	t
3	Дом	Расходы на дом	t
4	Здоровье	Расходы на здоровье	t
5	Досуг	Расходы на досуг	t
6	Связь	Расходы на связь	t
7	Образование	Расходы на образование	t
8	Спорт	Расходы на спорт	t
9	Одежда	Расходы на одежда	t
10	Кафе	Расходы на кафе	t
\.


--
-- Data for Name: category_plan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.category_plan (id_category, budget, id_month, valute, category_plan_id) FROM stdin;
1	9000.00	1	RUB	1
1	9000.00	2	RUB	2
1	9000.00	3	RUB	3
1	9000.00	4	RUB	4
1	9000.00	5	RUB	5
1	9000.00	6	RUB	6
1	9000.00	7	RUB	7
1	9000.00	8	RUB	8
1	9000.00	9	RUB	9
1	9000.00	10	RUB	10
\.


--
-- Data for Name: files; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.files (file_id, file_name, file_link, date_loaded) FROM stdin;
1	check-1.csv	\N	2026-12-18 23:59:24.878327
2	check-2.csv	\N	2026-12-18 23:59:24.878327
3	check-3.csv	\N	2026-12-18 23:59:24.878327
4	check-4.csv	\N	2026-12-18 23:59:24.878327
5	check-5.csv	\N	2026-12-18 23:59:24.878327
6	check-6.csv	\N	2026-12-18 23:59:24.878327
7	check-7.csv	\N	2026-12-18 23:59:24.878327
8	check-8.csv	\N	2026-12-18 23:59:24.878327
9	check-9.csv	\N	2026-12-18 23:59:24.878327
10	check-10.csv	\N	2026-12-18 23:59:24.878327
\.


--
-- Data for Name: monthly_consumption; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.monthly_consumption (user_id, month_id, month_amount, month_year, month_num, date_closed) FROM stdin;
1	1	3534.00	2026	11	2026-12-18 23:59:24.878327
1	2	9689.00	2026	12	2026-12-18 23:59:24.878327
2	3	1200.00	2026	11	2026-12-18 23:59:24.878327
3	4	190.00	2026	11	2026-12-18 23:59:24.878327
4	5	89.00	2026	11	2026-12-18 23:59:24.878327
5	6	45.00	2026	11	2026-12-18 23:59:24.878327
6	7	310.00	2026	11	2026-12-18 23:59:24.878327
7	8	540.00	2026	11	2026-12-18 23:59:24.878327
8	9	420.00	2026	11	2026-12-18 23:59:24.878327
9	10	650.00	2026	11	2026-12-18 23:59:24.878327
10	11	890.00	2026	11	2026-12-18 23:59:24.878327
\.


--
-- Data for Name: monthly_payment_category; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.monthly_payment_category (category_id, category_name, description) FROM stdin;
1	Продукты	Ежемесячные расходы
2	Транспорт	Ежемесячные расходы
3	Дом	Ежемесячные расходы
4	Здоровье	Ежемесячные расходы
5	Досуг	Ежемесячные расходы
6	Связь	Ежемесячные расходы
7	Образование	Ежемесячные расходы
8	Спорт	Ежемесячные расходы
9	Одежда	Ежемесячные расходы
10	Кафе	Ежемесячные расходы
\.


--
-- Data for Name: monthly_payment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.monthly_payment (user_id, payment_cost, valute, category_id, payment_id, payment_name, date_payment) FROM stdin;
1	650.00	RUB	6	1	Домашний интернет	10
2	650.00	RUB	6	2	Домашний интернет	10
3	650.00	RUB	6	3	Домашний интернет	10
4	650.00	RUB	6	4	Домашний интернет	10
5	650.00	RUB	6	5	Домашний интернет	10
6	650.00	RUB	6	6	Домашний интернет	10
7	650.00	RUB	6	7	Домашний интернет	10
8	650.00	RUB	6	8	Домашний интернет	10
9	650.00	RUB	6	9	Домашний интернет	10
10	650.00	RUB	6	10	Домашний интернет	10
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product (product_id, product_name, product_price, valute) FROM stdin;
1	Молоко	89.00	RUB
2	Билет	45.00	RUB
3	Лампа	310.00	RUB
4	Витамины	540.00	RUB
5	Кино	420.00	RUB
6	Интернет	650.00	RUB
7	Книга	890.00	RUB
8	Бассейн	400.00	RUB
9	Шарф	1200.00	RUB
10	Кофе	190.00	RUB
\.


--
-- Data for Name: shops; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.shops (shop_id, shop_adress, shop_category, shop_name) FROM stdin;
1	ул. Мира, 1	Розница	Магазин №1
2	ул. Мира, 2	Розница	Магазин №2
3	ул. Мира, 3	Розница	Магазин №3
4	ул. Мира, 4	Розница	Магазин №4
5	ул. Мира, 5	Розница	Магазин №5
6	ул. Мира, 6	Розница	Магазин №6
7	ул. Мира, 7	Розница	Магазин №7
8	ул. Мира, 8	Розница	Магазин №8
9	ул. Мира, 9	Розница	Магазин №9
10	ул. Мира, 10	Розница	Магазин №10
\.


--
-- Data for Name: receipt; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt (receipt_id, date, shop_id, amount_position, user_id, file_id, deleted_at) FROM stdin;
1	2026-12-18	\N	2	1	1	\N
2	2026-12-17	\N	2	1	2	\N
3	2026-12-16	\N	2	1	3	\N
4	2026-12-15	\N	2	1	4	\N
5	2026-12-14	\N	2	1	5	\N
6	2026-12-13	\N	2	1	6	\N
7	2026-12-12	\N	2	1	7	\N
8	2026-12-11	\N	2	1	8	\N
9	2026-12-10	\N	2	1	9	\N
10	2026-12-09	\N	2	1	10	\N
11	2026-12-08	\N	1	1	\N	\N
12	2026-12-07	\N	1	1	\N	\N
13	2026-12-06	\N	1	1	\N	\N
14	2026-12-05	\N	1	1	\N	\N
15	2026-12-04	\N	1	1	\N	\N
16	2026-12-03	\N	1	1	\N	\N
17	2026-12-02	\N	1	1	\N	\N
18	2026-12-01	\N	1	1	\N	\N
19	2026-11-30	\N	1	1	\N	\N
20	2026-11-29	\N	1	1	\N	\N
21	2026-11-28	\N	1	1	\N	\N
22	2026-11-27	\N	1	1	\N	\N
23	2026-11-26	\N	1	1	\N	\N
24	2026-11-25	\N	1	1	\N	\N
25	2026-11-24	\N	1	1	\N	\N
26	2026-11-23	\N	1	1	\N	\N
27	2026-11-22	\N	1	1	\N	\N
28	2026-11-21	\N	1	2	\N	\N
29	2026-11-20	\N	1	3	\N	\N
30	2026-11-19	\N	1	4	\N	\N
31	2026-11-18	\N	1	5	\N	\N
32	2026-11-17	\N	1	6	\N	\N
33	2026-11-16	\N	1	7	\N	\N
34	2026-11-15	\N	1	8	\N	\N
35	2026-11-14	\N	1	9	\N	\N
36	2026-11-13	\N	1	10	\N	\N
\.


--
-- Data for Name: receipt_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt_items (receipt_id, position_id, product_name, product_id, product_price, product_count, product_category_id, date_payment) FROM stdin;
1	2	Хлеб	\N	50.00	1	1	2026-12-18 00:00:00
1	3	Билет	\N	45.00	1	2	2026-12-18 00:00:00
2	5	Хлеб	\N	50.00	1	1	2026-12-17 00:00:00
2	6	Лампа	\N	310.00	1	3	2026-12-17 00:00:00
3	8	Хлеб	\N	50.00	1	1	2026-12-16 00:00:00
3	9	Витамины	\N	540.00	1	4	2026-12-16 00:00:00
4	11	Хлеб	\N	50.00	1	1	2026-12-15 00:00:00
4	12	Кино	\N	420.00	1	5	2026-12-15 00:00:00
5	14	Хлеб	\N	50.00	1	1	2026-12-14 00:00:00
5	15	Интернет	\N	650.00	1	6	2026-12-14 00:00:00
6	17	Хлеб	\N	50.00	1	1	2026-12-13 00:00:00
6	18	Книга	\N	890.00	1	7	2026-12-13 00:00:00
7	20	Хлеб	\N	50.00	1	1	2026-12-12 00:00:00
7	21	Бассейн	\N	400.00	1	8	2026-12-12 00:00:00
8	23	Хлеб	\N	50.00	1	1	2026-12-11 00:00:00
8	24	Шарф	\N	1200.00	1	9	2026-12-11 00:00:00
9	26	Хлеб	\N	50.00	1	1	2026-12-10 00:00:00
9	27	Кофе	\N	190.00	1	10	2026-12-10 00:00:00
10	29	Хлеб	\N	50.00	1	1	2026-12-09 00:00:00
10	30	Молоко	\N	89.00	1	1	2026-12-09 00:00:00
11	31	Билет	\N	45.00	1	2	2026-12-08 00:00:00
12	32	Лампа	\N	310.00	1	3	2026-12-07 00:00:00
13	33	Витамины	\N	540.00	1	4	2026-12-06 00:00:00
14	34	Кино	\N	420.00	1	5	2026-12-05 00:00:00
15	35	Интернет	\N	650.00	1	6	2026-12-04 00:00:00
16	36	Книга	\N	890.00	1	7	2026-12-03 00:00:00
17	37	Бассейн	\N	400.00	1	8	2026-12-02 00:00:00
18	38	Шарф	\N	1200.00	1	9	2026-12-01 00:00:00
19	39	Кофе	\N	190.00	1	10	2026-11-30 00:00:00
20	40	Молоко	\N	89.00	1	1	2026-11-29 00:00:00
21	41	Билет	\N	45.00	1	2	2026-11-28 00:00:00
22	42	Лампа	\N	310.00	1	3	2026-11-27 00:00:00
23	43	Витамины	\N	540.00	1	4	2026-11-26 00:00:00
24	44	Кино	\N	420.00	1	5	2026-11-25 00:00:00
25	45	Интернет	\N	650.00	1	6	2026-11-24 00:00:00
26	46	Книга	\N	890.00	1	7	2026-11-23 00:00:00
27	47	Бассейн	\N	400.00	1	8	2026-11-22 00:00:00
28	48	Шарф	\N	1200.00	1	9	2026-11-21 00:00:00
29	49	Кофе	\N	190.00	1	10	2026-11-20 00:00:00
30	50	Молоко	\N	89.00	1	1	2026-11-19 00:00:00
31	51	Билет	\N	45.00	1	2	2026-11-18 00:00:00
32	52	Лампа	\N	310.00	1	3	2026-11-17 00:00:00
33	53	Витамины	\N	540.00	1	4	2026-11-16 00:00:00
34	54	Кино	\N	420.00	1	5	2026-11-15 00:00:00
35	55	Интернет	\N	650.00	1	6	2026-11-14 00:00:00
36	56	Книга	\N	890.00	1	7	2026-11-13 00:00:00
\.


--
-- Data for Name: receipt_story; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt_story (id_old_receipt, copy_id, amount_position, user_id, transactions_id, payment_method, version, purchase_date, shop_id) FROM stdin;
1	1	1	1	1	Карта	1	2026-12-18	\N
2	2	1	1	2	Карта	1	2026-12-17	\N
3	3	1	1	3	Карта	1	2026-12-16	\N
4	4	1	1	4	Карта	1	2026-12-15	\N
5	5	1	1	5	Карта	1	2026-12-14	\N
6	6	1	1	6	Карта	1	2026-12-13	\N
7	7	1	1	7	Карта	1	2026-12-12	\N
8	8	1	1	8	Карта	1	2026-12-11	\N
9	9	1	1	9	Карта	1	2026-12-10	\N
10	10	1	1	10	Карта	1	2026-12-09	\N
\.


--
-- Data for Name: receipt_items_old; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipt_items_old (id_old_receipt, product_name, product_id, product_price, product_count, product_category_id, date_payment, date_changed, copy_id, id_position) FROM stdin;
1	Билет	\N	45.00	1	2	2026-12-18 00:00:00	2026-12-18 23:59:24.878327	1	1
2	Лампа	\N	310.00	1	3	2026-12-17 00:00:00	2026-12-18 23:59:24.878327	2	2
3	Витамины	\N	540.00	1	4	2026-12-16 00:00:00	2026-12-18 23:59:24.878327	3	3
4	Кино	\N	420.00	1	5	2026-12-15 00:00:00	2026-12-18 23:59:24.878327	4	4
5	Интернет	\N	650.00	1	6	2026-12-14 00:00:00	2026-12-18 23:59:24.878327	5	5
6	Книга	\N	890.00	1	7	2026-12-13 00:00:00	2026-12-18 23:59:24.878327	6	6
7	Бассейн	\N	400.00	1	8	2026-12-12 00:00:00	2026-12-18 23:59:24.878327	7	7
8	Шарф	\N	1200.00	1	9	2026-12-11 00:00:00	2026-12-18 23:59:24.878327	8	8
9	Кофе	\N	190.00	1	10	2026-12-10 00:00:00	2026-12-18 23:59:24.878327	9	9
10	Молоко	\N	89.00	1	1	2026-12-09 00:00:00	2026-12-18 23:59:24.878327	10	10
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sessions (session_id, session_token, user_id, created_at, expires_at) FROM stdin;
1	expired-demo-1	1	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
2	expired-demo-2	2	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
3	expired-demo-3	3	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
4	expired-demo-4	4	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
5	expired-demo-5	5	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
6	expired-demo-6	6	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
7	expired-demo-7	7	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
8	expired-demo-8	8	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
9	expired-demo-9	9	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
10	expired-demo-10	10	2026-12-08 23:59:24.878327+00	2026-12-15 23:59:24.878327+00
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.transactions (transactions_id, payment_method, valute, payment_amount, date_payment, receipt_id) FROM stdin;
1	Карта	RUB	95.00	2026-12-18 00:00:00	1
2	Карта	RUB	360.00	2026-12-17 00:00:00	2
3	Карта	RUB	590.00	2026-12-16 00:00:00	3
4	Карта	RUB	470.00	2026-12-15 00:00:00	4
5	Карта	RUB	700.00	2026-12-14 00:00:00	5
6	Карта	RUB	940.00	2026-12-13 00:00:00	6
7	Карта	RUB	450.00	2026-12-12 00:00:00	7
8	Карта	RUB	1250.00	2026-12-11 00:00:00	8
9	Карта	RUB	240.00	2026-12-10 00:00:00	9
10	Карта	RUB	139.00	2026-12-09 00:00:00	10
11	Карта	RUB	45.00	2026-12-08 00:00:00	11
12	Карта	RUB	310.00	2026-12-07 00:00:00	12
13	Карта	RUB	540.00	2026-12-06 00:00:00	13
14	Карта	RUB	420.00	2026-12-05 00:00:00	14
15	Карта	RUB	650.00	2026-12-04 00:00:00	15
16	Карта	RUB	890.00	2026-12-03 00:00:00	16
17	Карта	RUB	400.00	2026-12-02 00:00:00	17
18	Карта	RUB	1200.00	2026-12-01 00:00:00	18
19	Карта	RUB	190.00	2026-11-30 00:00:00	19
20	Карта	RUB	89.00	2026-11-29 00:00:00	20
21	Карта	RUB	45.00	2026-11-28 00:00:00	21
22	Карта	RUB	310.00	2026-11-27 00:00:00	22
23	Карта	RUB	540.00	2026-11-26 00:00:00	23
24	Карта	RUB	420.00	2026-11-25 00:00:00	24
25	Карта	RUB	650.00	2026-11-24 00:00:00	25
26	Карта	RUB	890.00	2026-11-23 00:00:00	26
27	Карта	RUB	400.00	2026-11-22 00:00:00	27
28	Карта	RUB	1200.00	2026-11-21 00:00:00	28
29	Карта	RUB	190.00	2026-11-20 00:00:00	29
30	Карта	RUB	89.00	2026-11-19 00:00:00	30
31	Карта	RUB	45.00	2026-11-18 00:00:00	31
32	Карта	RUB	310.00	2026-11-17 00:00:00	32
33	Карта	RUB	540.00	2026-11-16 00:00:00	33
34	Карта	RUB	420.00	2026-11-15 00:00:00	34
35	Карта	RUB	650.00	2026-11-14 00:00:00	35
36	Карта	RUB	890.00	2026-11-13 00:00:00	36
\.


--
-- Name: category_plan_category_plan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.category_plan_category_plan_id_seq', 10, true);


--
-- Name: files_file_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.files_file_id_seq', 10, true);


--
-- Name: month_plans_month_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.month_plans_month_id_seq', 10, true);


--
-- Name: monthly_consumption_month_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monthly_consumption_month_id_seq', 11, true);


--
-- Name: monthly_payment_category_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monthly_payment_category_category_id_seq', 10, true);


--
-- Name: monthly_payment_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monthly_payment_payment_id_seq', 10, true);


--
-- Name: product_category_product_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_category_product_category_id_seq', 10, true);


--
-- Name: product_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_product_id_seq', 10, true);


--
-- Name: receipt_items_old_id_position_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_items_old_id_position_seq', 10, true);


--
-- Name: receipt_items_position_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_items_position_id_seq', 56, true);


--
-- Name: receipt_receipt_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_receipt_id_seq', 36, true);


--
-- Name: receipt_story_copy_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.receipt_story_copy_id_seq', 10, true);


--
-- Name: sessions_session_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sessions_session_id_seq', 10, true);


--
-- Name: shops_shop_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.shops_shop_id_seq', 10, true);


--
-- Name: transactions_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.transactions_transactions_id_seq', 36, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_user_id_seq', 10, true);


--
-- PostgreSQL database dump complete
--

\unrestrict fgtqR8hCP2qrrV0O1NAhLsAElfkNwDPcHAOB5FrrOkD244AbzOf9ouGMnlwwdXs

