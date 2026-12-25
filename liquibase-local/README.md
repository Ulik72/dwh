# liquibase-local

Учебный стенд: три базы Postgres (`dev`, `stage`, `prod`) с уже созданной схемой `core` и Liquibase, который сначала фиксирует существующие объекты, а потом накатывает новые миграции.

## Что здесь есть

- Один контейнер Postgres 15, внутри него три базы-стенда.
- Схема `core`, таблицы `customers`, `products`, `orders`, два индекса и представление `v_order_details` создаются **без Liquibase** — скриптом инициализации.
- Baseline-миграции описывают эти же объекты. На уже заполненной базе они не выполнят SQL, а запишутся в журнал как `MARK_RAN`.
- Новая миграция (таблица `payments`, функция `fn_order_total`, индекс, таблица настроек `settings`) лежит в примере и подключается отдельно на шаге 2.
- Стенды отличаются через **контексты** (`context`)

## Что понадобится

- Docker Desktop (должен быть запущен).
- Команды ниже выполняй из папки `liquibase-local` в PowerShell.

Проверка, что Docker доступен:

```powershell
docker version
docker compose version
```

## Как устроен запуск Liquibase

В `docker-compose.yml` у сервиса `liquibase` нет `env_file:`. Вместо этого в секции `environment` стоят ссылки вида `${LIQUIBASE_COMMAND_URL}`. Их значения подставляет сам Compose из файла, который ты передаёшь флагом `--env-file`.

Поэтому команда всегда такая:

```powershell
docker compose --env-file .env.dev run --rm liquibase update
```

- `--env-file .env.dev` (или `.env.stage` / `.env.prod`) — какой стенд.
- `run --rm liquibase` — запустить сервис один раз и удалить контейнер после команды.
- последнее слово (`update`, `status`, `updateSql`, `history`, `rollbackCount` …) подменяет команду по умолчанию.

Сервис `liquibase` висит на профиле `liquibase`, поэтому обычный `docker compose up -d` поднимает **только Postgres** и сам миграции не накатывает. Команда `run liquibase` этот профиль включает сама.

Проверить, что подстановка сработала (в выводе должен быть `jdbc:postgresql://postgres:5432/dev`):

```powershell
docker compose --profile liquibase --env-file .env.dev config
```

Не запускай Liquibase без `--env-file`: URL и пароль останутся пустыми.

В каждом `.env.*` есть ещё `LIQUIBASE_COMMAND_CONTEXT_FILTER` — контекст стенда (`dev`, `stage` или `prod`). Compose передаёт его в контейнер так же, как URL. В выводе `config` выше должна быть строка `LIQUIBASE_COMMAND_CONTEXT_FILTER: dev`.

Служебные таблицы Liquibase (`databasechangelog`, `databasechangeloglock`) живут в схеме `public`. Объекты приложения — в `core`.

---

## Контексты 

Changelog один на все стенды. Различия задаются двумя способами.

### Контекст (`context`) — какие changeset'ы выполнять

В formatted SQL контекст пишется в строке `--changeset`:

```sql
--changeset ya.samorai:release-001-insert-settings-api-url-dev context:dev
--changeset ya.samorai:baseline-create-index-products-name-stage-prod context:stage,prod
```

- Changeset без `context` выполняется на всех стендах.
- Changeset с `context:dev` выполняется, только если Liquibase запущен с контекстом `dev`. На других стендах он пропускается (в выводе `update` — строка `Filtered out`) и **в их журнал не попадает**.
- `context:stage,prod` — на stage или на prod.

Контекст при запуске задаёт переменная `LIQUIBASE_COMMAND_CONTEXT_FILTER` из `.env.dev` / `.env.stage` / `.env.prod` (то же самое, что параметр `--context-filter`). Поэтому команда запуска не меняется: стенд выбирается файлом `--env-file`.

**Внимание: `update` без контекста выполнит ВСЁ** — changeset'ы всех стендов подряд (dev, stage и prod). Например, на одну базу попытаются вставиться три разных `api_url`. Поэтому `LIQUIBASE_COMMAND_CONTEXT_FILTER` должен быть задан в каждом `.env`-файле, а Liquibase всегда запускается с `--env-file`.




---

## 0. Поднять Postgres и посмотреть, что уже есть

```powershell
docker compose up -d postgres
```

Дождись статуса healthy (обычно 10–20 секунд):

```powershell
docker compose ps
```
Можно глянуть в DBeaver
Проверь, что базы и объекты на месте. Скрипты инициализации уже создали схему `core` 
: базы `dev`, `stage`, `prod`; схема `core`; таблицы `customers`, `products`, `orders`; индексы `idx_orders_customer_id`, `idx_products_name` (на dev он по `name`, на stage и prod — по `lower(name)`); представление `v_order_details`. В таблицах есть пара тестовых строк.


Если объектов нет, скорее всего том уже существовал, и init-скрипты не запустились. Тогда полный сброс: `docker compose down -v` и снова `up -d postgres`. Это удалит данные всех трёх баз.

---

## Шаг 1. Миграция существующих объектов (baseline)

Пока в `changelog/releases/` лежит только `release-001.sql.example`. `includeAll` подхватывает исключительно файлы `*.sql`, поэтому сейчас применится только baseline.

### 1.1. Посмотреть, что Liquibase хочет сделать, и накатить на dev

```powershell
docker compose --env-file .env.dev run --rm liquibase status
docker compose --env-file .env.dev run --rm liquibase updateSql
docker compose --env-file .env.dev run --rm liquibase update
```


### 1.2. Посмотреть служебные таблицы в Postgres


SELECT id, author, filename, exectype, contexts, md5sum, orderexecuted FROM public.databasechangelog ORDER BY orderexecuted;"



### 1.3. Повторить для stage и prod

```powershell
docker compose --env-file .env.stage run --rm liquibase update
docker compose --env-file .env.prod run --rm liquibase update
```

Журнал каждой базы свой. Проверка:
Смотрим Идекс, он отличается 


### 1.4. Поставить тег — точку отката

Тег ставится уже после того, как baseline записан в журнал. Делай это на том стенде, где будешь пробовать шаг 2 (ниже — `dev`; если будешь откатывать stage или prod, поставь тег и там, с `--env-file .env.stage` / `.env.prod`):

```powershell
docker compose --env-file .env.dev run --rm liquibase tag baseline
```

Проверка: в `databasechangelog` у последнего применённого changeset в колонке `tag` появится `baseline`.

```powershell
docker exec -it liquibase-local-postgres psql -U postgres -d dev -c "SELECT id, exectype, tag FROM public.databasechangelog ORDER BY orderexecuted;"
```

---

## Шаг 2. Новая миграция

Пример лежит в `changelog/releases/release-001.sql.example`. Он добавляет:



### 2.1. Включить релиз

Переименуй файл (в Проводнике или так):

```powershell
Rename-Item .\changelog\releases\release-001.sql.example release-001.sql
```

`includeAll` в master подхватит его автоматически — править XML не нужно.

### 2.2. Посмотреть SQL и накатить на dev


docker compose --env-file .env.dev run --rm liquibase status
docker compose --env-file .env.dev run --rm liquibase updateSql
docker compose --env-file .env.dev run --rm liquibase update


```powershell
docker compose --env-file .env.stage run --rm liquibase update
docker compose --env-file .env.prod run --rm liquibase update
```



### 2.3. Проверить журнал и новые объекты




История команд Liquibase:

```powershell
docker compose --env-file .env.dev run --rm liquibase history
```

### 2.4. Откат до тега

Откат в бесплатном Liquibase идёт с конца, не точечно. Так как перед шагом 2 ты поставил тег `baseline`, можно откатиться ровно к нему — снимутся только новые changeset релиза:

```powershell
docker compose --env-file .env.dev run --rm liquibase rollback baseline
```

Откат тоже учитывает контекст: на dev откатятся dev-шаги (тестовые клиенты удалятся), а changeset'ы stage и prod не трогаются, потому что на dev их нет в журнале.

Либо по числу шагов. На dev у релиза их 8, на stage и prod — по 7 (откат идёт в обратном порядке):

```powershell
docker compose --env-file .env.dev run --rm liquibase rollbackCount 8
```

После отката:

```powershell
docker exec -it liquibase-local-postgres psql -U postgres -d dev -c "SELECT id, exectype, tag FROM public.databasechangelog ORDER BY orderexecuted;"
docker exec -it liquibase-local-postgres psql -U postgres -d dev -c "\dt core.payments"
```

Журнал снова только из baseline, таблиц `payments` и `settings` нет, тестовые клиенты на dev удалены. Чтобы накатить релиз ещё раз, просто повтори `update`.



---

## Полный сброс

```powershell
docker compose down -v
```

Команда остановит контейнеры и **удалит том со всеми тремя базами**. После следующего `docker compose up -d postgres` init-скрипты создадут схему `core` заново.

Если ты уже переименовывал релиз в `release-001.sql` и хочешь пройти шаги 1 и 2 с чистого листа, верни файл обратно:

```powershell
Rename-Item .\changelog\releases\release-001.sql release-001.sql.example
```

---

## Полезные замечания

- Init-скрипты в `initdb/` выполняются только на пустом томе. Просто перезапуск контейнера их не повторит.
- Порт `5432` на машине должен быть свободен. Если его занял другой Postgres (в том числе контейнер из `liquibase-project`), останови его или смени проброс порта в `docker-compose.yml`.
- Хост в JDBC URL — `postgres` (имя сервиса в Docker-сети). Это не `localhost`: из контейнера Liquibase `localhost` указывал бы на себя.
- В реальном проекте пароли не держат в `.env.*` в git, а подставляют из CI или хранилища секретов. Здесь пароль `postgres` только для учёбы.
- Применённые changeset не меняй. Исправление — всегда новый changeset.



dev,stage,prod.