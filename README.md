# Чеклист

Веб-приложение для учёта ежедневных покупок. Можно ввести чек вручную или загрузить CSV, посмотреть состав покупки, изменить или удалить чек. На главной странице доступны фильтр по месяцу, общая сумма и средний чек. Администратор добавляет общие категории.

## Запуск в Windows PowerShell

Нужны Python 3.12 и PostgreSQL 17. Команды выполняются из корня проекта. Для варианта ниже потребуется запущенный Docker Desktop.

### 1. Установите зависимости

```powershell
git clone https://github.com/zloy27/daily-expenses.git
Set-Location daily-expenses
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

### 2. Подготовьте отдельную базу

Если PostgreSQL уже работает, создайте пустую базу и укажите её параметры в `.env`. Для новой локальной установки можно запустить отдельный контейнер. Команды ниже рассчитаны на свободный порт 5433. Если он занят, выберите другой порт и укажите его также в `.env`.

```powershell
Copy-Item .env.example .env -NoClobber
notepad .env
```

Впишите собственный пароль после `PGPASSWORD=` и сохраните файл. Для команды ниже используйте пароль из букв и цифр без кавычек. Файл `.env` содержит данные для подключения к PostgreSQL, он исключён из Git.

```powershell
$dbPassword = (Get-Content .env | Where-Object { $_ -like 'PGPASSWORD=*' }) -replace '^PGPASSWORD=', ''
docker run --name checklist-pg -d -p 127.0.0.1:5433:5432 -e POSTGRES_DB=daily_expenses -e POSTGRES_USER=expenses_user -e "POSTGRES_PASSWORD=$dbPassword" -v checklist-data:/var/lib/postgresql/data postgres:17
docker exec checklist-pg pg_isready -U expenses_user -d daily_expenses
```

Дождитесь ответа `accepting connections` от последней команды. При повторном запуске достаточно выполнить `docker start checklist-pg`, если контейнер остановлен.

### 3. Создайте таблицы и загрузите пример

**Только для новой учебной базы.** Скрипт `db/test_data.sql` выполняет `TRUNCATE` и удаляет прежние данные приложения, в том числе пользователей и чеки. Выполните инициализацию один раз. Для обычного запуска перейдите сразу к шагу 4.

```powershell
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
Get-Content -Encoding utf8 db/schema.sql,db/view.sql,db/test_data.sql | docker exec -i checklist-pg psql -X -1 -v ON_ERROR_STOP=1 -U expenses_user -d daily_expenses
```

Если используете собственный PostgreSQL, выполните в новой базе файлы `db/schema.sql`, `db/view.sql`, `db/test_data.sql` в этом порядке. Представление `receipt_total` требуется для списка чеков.

### 4. Запустите приложение

```powershell
.\.venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8000
```

Откройте [страницу входа](http://127.0.0.1:8000/login) или [регистрацию](http://127.0.0.1:8000/register). Без действующей сессии запрос к `/` возвращает 401. Остановка сервера — Ctrl+C.

| Учебная роль | Логин | Пароль |
|---|---|---|
| Пользователь | zloy | 12345 |
| Администратор | prepod | admin123 |

Эти учётные записи предназначены только для локальной демонстрации. У пользователя есть чек на 130 ₽. Для проверки разграничения прав войдите под администратором и добавьте категорию. Пользователь сможет выбрать её при вводе товара.

## Импорт CSV

Один файл создаёт один чек за текущую дату сервера. Формат — UTF-8, разделитель столбцов — запятая, дробной части — точка. Цена указана за единицу. Количество — положительное целое число. Номера активных категорий показаны в окне импорта.

[Пример CSV](examples/pokupki.csv) использует категорию 1 из тестовых данных. Для другой базы скачайте пример из окна импорта.

## Тесты

```powershell
.\.venv\Scripts\python.exe -m pytest -q
```

В `tests/test_receipts.py` пять модульных тестов. Они проверяют создание товарной позиции, отклонение отрицательной цены и пустого чека, разрешение доступа администратору и отказ обычному пользователю. Сервер и база для этих тестов не требуются.

## Структура

- `main.py` — маршруты FastAPI, проверка прав, сессии и обработка CSV.
- `schemas.py` — входные модели Pydantic.
- `database.py` — соединение с PostgreSQL через Psycopg 3.
- `db/` — схема, представления и учебные данные.
- `templates/` — шаблоны Jinja2 с наследованием.
- `static/` — CSS, иллюстрация и JavaScript. После изменения чека Fetch получает обновлённый список без перезагрузки страницы.
