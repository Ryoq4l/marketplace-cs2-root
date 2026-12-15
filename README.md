# CS2 Marketplace — Root

Микросервисный маркетплейс скинов CS2: каталог, покупка, продажа, внутренний кошелёк, история сделок и веб-интерфейс.

Проект состоит из независимых репозиториев (не монорепо), которые связываются через **Eureka** (service discovery), **API Gateway** и **OpenFeign**.

## Репозитории

| Репозиторий | Порт | Назначение |
|---|---|---|
| [marketplace-gateway](https://github.com/Ryoq4l/marketplace-gateway) | `8080` | Единая точка входа, маршрутизация, CORS, Swagger UI |
| [marketplace-auth](https://github.com/Ryoq4l/marketplace-auth) | `8081` | Вход через Steam (OAuth2), JWT access/refresh, профиль |
| [marketplace-catalog](https://github.com/Ryoq4l/marketplace-catalog) | `8083` | Скины, листинги, фильтры, инвентарь, продажа системе |
| [marketplace-order](https://github.com/Ryoq4l/marketplace-order) | `8084` | Покупка, продажа, корзина, история сделок |
| [marketplace-wallet](https://github.com/Ryoq4l/marketplace-wallet) | `6767` | Баланс USD, депозит/вывод, hold/complete, транзакции |
| [marketplace-eureka](https://github.com/Ryoq4l/marketplace-eureka) | `8761` | Service Discovery |
| [marketplace-common](https://github.com/Ryoq4l/marketplace-common) | — | Общая библиотека ошибок и исключений |
| [marketplace-infra](https://github.com/Ryoq4l/marketplace-infra) | — | Docker Compose, скрипты, CI/CD, `init.sql` |
| [marketplace-secrets](https://github.com/Ryoq4l/marketplace-secrets) | — | Приватный репозиторий с `secrets.env` |
| [skin-market-frontend](https://github.com/Ryoq4l/skin-market-frontend) | `5173` | Фронтенд React + Vite |

## Стек

- **Бэкенд:** Java 21, Spring Boot 4.1.x, Spring Cloud 2025.1.x (Eureka, Gateway WebFlux, OpenFeign), Spring Security + JJWT, Spring Data JPA / Hibernate, MySQL 8.4, Swagger/OpenAPI 3.
- **Фронтенд:** React 19, TypeScript 6, Vite 8, Tailwind CSS 4, react-router-dom, axios, Roboto + Great Vibes.
- **Инфраструктура:** Docker, Docker Compose, GitHub Actions + self-hosted runner, `steam-auth-proxy`.

## Архитектура

```mermaid
flowchart TB
    UI["Браузер / Frontend (React, :5173)"]
    GW["marketplace-gateway (:8080)"]
    EU["Eureka Server (:8761)"]
    AUTH["marketplace-auth (:8081)"]
    CAT["marketplace-catalog (:8083)"]
    ORD["marketplace-order (:8084)"]
    WAL["marketplace-wallet (:6767)"]
    PROXY["steam-auth-proxy (:19000)"]
    DB[("MySQL 8.4 (:3306)<br/>auth_db / catalog_db / order_db / wallet_db")]

    UI --> GW
    GW -->|lb://marketplace-auth| AUTH
    GW -->|lb://marketplace-catalog| CAT
    GW -->|lb://marketplace-order| ORD
    GW -->|lb://marketplace-wallet| WAL
    AUTH -->|OIDC| PROXY
    AUTH -->|Feign: создать кошелёк| WAL
    ORD -->|Feign: листинги| CAT
    ORD -->|Feign: списание/зачисление| WAL
    AUTH --> DB
    CAT --> DB
    ORD --> DB
    WAL --> DB
    AUTH -. регистрация .-> EU
    CAT -. регистрация .-> EU
    ORD -. регистрация .-> EU
    WAL -. регистрация .-> EU
    GW -. discovery .-> EU
```

## Запуск

### Требования

- Docker Desktop (Windows/macOS) или Docker Engine + Compose v2 (Linux)
- Git
- Node.js 20+ и npm — для фронтенда
- Для CI-деплоя: self-hosted GitHub Actions runner на машине с Docker
- Переменные окружения для compose:
  `DB_ROOT_PASSWORD`, `DB_PASSWORD`, `JWT_SECRET`, `STEAM_API_KEY`, `STEAM_CLIENT_SECRET`

### Вариант 1 — локальный запуск через `up.ps1`

Скрипт сам клонирует/обновляет приватный `marketplace-secrets` в `C:\temp\marketplace-secrets`, загружает `secrets.env` в окружение процесса и поднимает весь стек.

```powershell
$env:GITHUB_PAT = "<ваш GitHub PAT с доступом к marketplace-secrets>"
cd marketplace-infra
.\up.ps1
```

### Вариант 2 — вручную с `secrets.env` (PowerShell)

Если репозитории и `marketplace-secrets` уже лежат рядом:

```powershell
Get-Content "..\marketplace-secrets\secrets.env" | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.*)$') {
        [Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim(), "Process")
    }
}
cd marketplace-infra
docker compose up -d --build
```

Важно: при ручной пересборке отдельного сервиса (`docker compose up -d --build catalog`) переменные окружения должны быть загружены в текущую сессию. Без `JWT_SECRET` сервис не стартует (`WeakKeyException`).

### Вариант 3 — вручную через `.env`

Создать `marketplace-infra/.env` (файл в `.gitignore`):

```dotenv
DB_ROOT_PASSWORD=...
DB_PASSWORD=...
JWT_SECRET=...
STEAM_API_KEY=...
STEAM_CLIENT_SECRET=...
```

Затем:

```bash
cd marketplace-infra
docker compose up -d --build
```

### Вариант 4 — CI/CD (self-hosted runner)

1. `windows_start.bat` (Windows) или `linux_start.sh` (Linux) устанавливает Git, JDK 21, Maven, Docker и скачивает Actions Runner v2.339.0 в `~/actions-runner`.
2. Быстрая настройка и установка раннера как службы на Windows: запустить от администратора `setup_runner.bat` (токен можно передать аргументом или ввести по запросу). Токен берётся в **Settings → Actions → Runners → New self-hosted runner** репозитория `marketplace-infra`.
3. Push в `main`/`master` запускает `.github/workflows/deploy.yml`: workflow берёт секреты из GitHub Actions secrets, создаёт временный `.env`, выполняет `docker compose up -d --build` и удаляет `.env`.
4. Статус деплоя: [Actions marketplace-infra](https://github.com/Ryoq4l/marketplace-infra/actions).

### Фронтенд

```bash
cd frontend/marketplace-web
npm install
npm run dev
```

- UI: http://localhost:5173
- Vite проксирует `/api` на Gateway `http://localhost:8080`.
- Сборка: `npm run build`, превью: `npm run preview`, линт: `npm run lint`.

### Проверка после запуска

- Контейнеры: `docker ps`
- Eureka: http://localhost:8761
- Swagger UI: http://localhost:8080/swagger-ui.html
- Каталог: `GET http://localhost:8080/api/v1/items?page=0&size=20`
- После перезапуска сервисов Eureka/Gateway могут обновлять реестр 30–60 секунд.

### Пересборка одного сервиса

```bat
cd marketplace-infra
rebuild-auth.bat
rebuild-catalog.bat
rebuild-gateway.bat
rebuild-order.bat
rebuild-wallet.bat
```

## Бизнес-требования и их реализация

| Бизнес-требование | Реализация | Сервис |
|---|---|---|
| Вход без пароля, безопасная сессия | Steam OAuth2 через `steam-auth-proxy`, JWT access/refresh в HttpOnly cookie | `auth` |
| Автоматическое создание кошелька | Feign-вызов `POST /user` при регистрации (best-effort) | `auth` → `wallet` |
| Каталог скинов | Импорт из CSGO-API, демо-листинги, пагинация | `catalog` |
| Поиск, фильтры и сортировка | Поиск по названию, фильтры по оружию, редкости, цене и float; сортировка `relevance`, `newest`, `price_asc`, `price_desc` | `catalog` + фронтенд |
| Прозрачность лота | Название, редкость, износ, float, цена и продавец в карточке/модальном окне | `catalog` + фронтенд |
| Покупка одного лота | `POST /orders/buy`: проверка `AVAILABLE`, заказ, `reserve → sold`, списание с баланса | `order`, `catalog`, `wallet` |
| Покупка нескольких лотов | Корзина + `POST /orders/buy-multiple` с суммарным списанием | `order`, `catalog`, `wallet` |
| Управление балансом | Пополнение/вывод в USD, доступный и замороженный баланс, история транзакций | `wallet` |
| Продажа скинов системе | Выбор предметов в инвентаре, `POST /orders/sell`, выкупная цена и зачисление на баланс | `order`, `catalog`, `wallet` |
| Инвентарь пользователя | `GET /inventory/my`, мультивыбор, сортировка, продажа выбранных | `catalog` + фронтенд |
| История сделок | `GET /orders/history`: покупки/продажи со снимком предмета (название, изображение, редкость), ролью и суммой | `order` + фронтенд |
| Прозрачность и безопасность | Единый формат ошибок, валидация на сервере, разграничение доступа по JWT, секреты вне кода | все сервисы |
| Удобный интерфейс | Тёмная графитово-бордовая тема, адаптивная сетка, быстрый просмотр товара в модальном окне, dropdown профиля с историей сделок | фронтенд |
| Устойчивость и развёртывание | Docker Compose, healthcheck MySQL, Eureka, CI/CD через self-hosted runner | `infra` |

## Нюансные архитектурные решения и аргументация

1. **Отдельная БД на сервис (`auth_db`, `catalog_db`, `order_db`, `wallet_db`).**
   Сервисы не читают таблицы друг друга напрямую: обмен идёт через REST/Feign. Это даёт изоляцию доменов и независимое изменение схем, но требует оркестрации вместо распределённых транзакций.

2. **Eureka + Gateway + OpenFeign.**
   Gateway — единственная внешняя точка входа: скрывает внутренние порты, централизует CORS и Swagger. Сервисы находят друг друга по имени через Eureka (`lb://...`), поэтому IP/порты не захардкожены.
   Нюанс маршрутизации: `auth`-контроллеры уже имеют префикс `/api/v1/auth`, поэтому для него `StripPrefix` не применяется; для `wallet` используется `StripPrefix=3`, для `catalog` и `order` — `StripPrefix=2`.

3. **Steam OAuth2 вынесен в `steam-auth-proxy`.**
   Пароль Steam никогда не попадает в приложение и не хранится в БД. `auth` получает только Steam ID. Access-токен — JWT (`userId`, `roles`, `sub`), refresh-токен — UUID в БД. `JwtAuthFilter` читает токен из `Authorization: Bearer` или cookie `jwt`, поэтому одинаково работает с фронтендом и внутренними вызовами.

4. **Заказ как оркестратор без распределённой транзакции.**
   `OrderService` последовательно вызывает `CatalogClient` и `WalletClient`. Покупка идёт по цепочке `reserve → sold → withdraw`, продажа — `sell-to-system → deposit`. Ошибки списания/зачисления логируются и не откатывают уже переданный предмет — сознательный компромисс в пользу простоты (KISS) без 2PC/Saga. Для повышения надёжности в БД заказов сохраняется снимок предмета (`itemName`, `itemImage`, `itemRarity`), поэтому история не зависит от удалённых листингов.

5. **Выкупная цена в каталоге.**
   Единый `resolveMarketPrice`: минимальная цена `AVAILABLE` → последняя цена продажи → цена старого листинга → `422`, если рыночной цены нет. Выкуп продавцу — `marketPrice × 0.85`, повторный листинг системы — `marketPrice × 0.95` (константы `BUYOUT_RATE` и `RESALE_RATE`). Это убирает магические числа и делает ценообразование предсказуемым.

6. **Идемпотентность кошелька.**
   Уникальный индекс `(deal_id, type)` и проверки `existsByDealIdAndType`/`existsByOperationIdAndType` защищают от повторных списаний/зачислений. Для `hold`/`complete` используется пессимистичная блокировка `findByUserIdForUpdate`, чтобы исключить гонки по балансу.

7. **Единая библиотека ошибок (`marketplace-common`).**
   Все сервисы возвращают одинаковый JSON `ErrorResponse` с `ErrorCode` и HTTP-статусом. Библиотека подключается через `@ComponentScan("org.adelok.common")` и публикуется в GitHub Packages, что сокращает дублирование контроллеров ошибок. В ней оставлены только реально используемые исключения и обработчики.

8. **Фронтенд без лишнего состояния и зависимостей.**
   Авторизация и корзина реализованы через React Context, корзина сохраняется в `localStorage`, карточка товара открывает модальное окно (`ProductDetails` с вариантом `modal`), а прямой маршрут `/buy/:id` использует тот же компонент. Шрифты подключены локально через `@fontsource`, поэтому UI не зависит от внешних CDN.

9. **Безопасность и эксплуатация.**
   Секреты не коммитятся в сервисные репозитории: локально используются `marketplace-secrets/secrets.env` или `.env`, в CI — GitHub Actions secrets с удалением временного `.env`. Публичные эндпоинты ограничены каталогом, OAuth2-флоу, refresh и logout; остальные требуют JWT. Для продакшена `secure` у cookie и `localhost`-адреса нужно заменить на реальный домен и HTTPS.

## Диаграммы взаимодействия

### 1. Вход через Steam (OAuth2)

```mermaid
sequenceDiagram
    participant B as Браузер
    participant GW as Gateway :8080
    participant A as Auth :8081
    participant SP as steam-auth-proxy :19000
    participant W as Wallet :6767
    participant DB as MySQL

    B->>GW: GET /oauth2/authorization/steam
    GW->>A: /oauth2/authorization/steam
    A->>B: Redirect на steam-auth-proxy
    B->>SP: Авторизация Steam
    SP-->>B: Redirect /login/oauth2/code/steam
    B->>GW: GET /login/oauth2/code/steam
    GW->>A: callback
    A->>DB: найти/создать User по steamId
    A->>W: POST /user (Bearer JWT) — создать кошелёк
    W->>DB: wallet + первичная запись
    A-->>B: 302 /oauth-success + Set-Cookie jwt, refresh_token
    B->>GW: GET /oauth-success
    GW->>A: /oauth-success
    A-->>B: 302 на http://localhost:5173
```

### 2. Покупка одного лота

```mermaid
sequenceDiagram
    participant B as Браузер
    participant GW as Gateway
    participant O as Order :8084
    participant C as Catalog :8083
    participant W as Wallet :6767
    participant DB as MySQL

    B->>GW: POST /api/v1/orders/buy {listingId, buyerId}
    GW->>O: POST /orders/buy (JWT)
    O->>O: проверить buyerId == userId из JWT
    O->>C: GET /items/{id}
    C-->>O: listing (AVAILABLE, price, skin)
    O->>DB: INSERT order (COMPLETED + снимок предмета)
    O->>C: POST /items/{id}/reserve
    C->>DB: listing.status = RESERVED
    O->>C: POST /items/{id}/sold?buyerId=
    C->>DB: listing.status = SOLD, owner = buyer, item.status = INVENTORY
    O->>W: POST /user/withdraw (amount, dealId)
    W->>DB: available_balance -= amount, transaction WITHDRAW
    W-->>O: WalletResponse
    O-->>B: 200 OK
```

### 3. Покупка нескольких лотов (корзина)

```mermaid
sequenceDiagram
    participant B as Браузер
    participant O as Order
    participant C as Catalog
    participant W as Wallet
    participant DB as MySQL

    B->>O: POST /orders/buy-multiple [listingIds]
    loop для каждого listingId
        O->>C: GET /items/{id}
        O->>DB: INSERT order + снимок предмета
        O->>C: POST /items/{id}/reserve
        O->>C: POST /items/{id}/sold?buyerId=
    end
    alt список не пуст
        O->>W: POST /user/withdraw (totalPrice, dealId первого лота)
        W->>DB: списать сумму, transaction WITHDRAW
    end
    O-->>B: 200 OK
```

### 4. Продажа предмета системе (выкуп)

```mermaid
sequenceDiagram
    participant B as Браузер
    participant GW as Gateway
    participant O as Order :8084
    participant C as Catalog :8083
    participant W as Wallet :6767
    participant DB as MySQL

    B->>GW: POST /api/v1/orders/sell {userItemId, sellerId}
    GW->>O: POST /orders/sell (JWT)
    O->>C: POST /items/sell-to-system?userItemId=&sellerId=
    C->>DB: проверить владельца/статус, рассчитать marketPrice
    C->>DB: удалить старый SOLD-листинг, создать AVAILABLE листинг
    C-->>O: buyoutPrice (marketPrice × 0.85)
    O->>C: GET /items/user-item/{id} (снимок предмета)
    O->>DB: INSERT order (seller = user, buyer = system)
    O->>W: POST /user/deposit (buyoutPrice, dealId)
    W->>DB: available_balance += amount, transaction DEPOSIT
    O-->>B: 200 OK
```

### 5. История сделок

```mermaid
sequenceDiagram
    participant B as Браузер (Header / профиль)
    participant GW as Gateway
    participant O as Order
    participant C as Catalog
    participant DB as MySQL

    B->>GW: GET /api/v1/orders/history
    GW->>O: GET /orders/history (JWT userId)
    O->>DB: SELECT orders WHERE buyer_id = userId OR seller_id = userId ORDER BY created_at DESC LIMIT 50
    loop для заказов без снимка предмета
        alt есть listingId
            O->>C: GET /items/{listingId}
        else есть skinId
            O->>C: GET /items/skin/{skinId}
        end
        C-->>O: name, imageUrl, rarity
    end
    O-->>B: список сделок (role BUY/SELL, price, itemName, itemImage, itemRarity, createdAt)
```
