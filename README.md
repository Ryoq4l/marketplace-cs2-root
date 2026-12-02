# CS2 Marketplace Backend

Микросервисный бэкенд для торговой площадки скинов CS2. 
Проект построен на Java 21, Spring Boot 4 и Spring Cloud.

### Архитектура

Проект разделен на независимые микросервисы, которые общаются друг с другом через Eureka (Service Discovery) и Feign (HTTP-клиенты).

### Микросервисы

| Сервис | Порт | Описание |
| :--- | :--- | :--- |
| [Gateway](https://github.com/Ryoq4l/marketplace-gateway) | `8080` | Единая точка входа, маршрутизация, CORS |
| [Auth Service](https://github.com/Ryoq4l/marketplace-auth) | `8081` | Вход через Steam (OAuth2), выдача JWT |
| [Wallet Service](https://github.com/Ryoq4l/marketplace-wallet) | `6767` | Кошелек, списание, холды, транзакции |
| [Catalog Service](https://github.com/Ryoq4l/marketplace-catalog) | `8083` | Каталог скинов, инвентарь, листинги |
| [Order Service](https://github.com/Ryoq4l/marketplace-order) | `8084` | Оркестратор заказов, Trade Protection |
| [Eureka Server](https://github.com/Ryoq4l/marketplace-eureka) | `8761` | Service Discovery (реестр сервисов) |
| [Common](https://github.com/Ryoq4l/marketplace-common) | `none` | Exception handler (локальный) |

### Инфраструктура
- [Marketplace Infra](https://github.com/Ryoq4l/marketplace-infra) — Docker Compose, MySQL, Steam-proxy, CI/CD.

## Требования
- Docker Desktop (Windows/Mac) или Docker Engine (Linux)
- Docker Compose v2
- Git

## Запуск и развертывание (строго через CI/CD)

> **Важно:** Прямой ручной запуск через `docker compose` устарел. Развертывание и запуск всего стека теперь осуществляются **строго через GitHub Actions (CI/CD)**.

### Как это работает
1. Вы делаете `push` в ветку `main`/`master` любого из репозиториев (или в инфраструктурный репозиторий).
2. GitHub Actions перехватывает изменения и отправляет задачу на **Self-hosted Runner**, который развернут локально на учебном ПК.
3. Runner автоматически подставляет секреты (из GitHub Secrets) в переменные окружения, чтобы не хранить их в коде.
4. Запускается сборка всех Docker-образов и поднятие контейнеров через `docker compose up -d --build`.
5. Временный файл с секретами (`.env`) мгновенно удаляется после запуска, оставляя только работающие контейнеры.

### Как проверить статус деплоя
Перейдите во вкладку **Actions** инфраструктурного репозитория:
 [https://github.com/Ryoq4l/marketplace-infra/actions](https://github.com/Ryoq4l/marketplace-infra/actions)

Если последний запуск отмечен **зеленой галочкой**, значит проект успешно развернут на локальном ПК и готов к работе.

### Просмотр API (Swagger UI)
После успешного деплоя все сервисы доступны локально. Откройте в браузере:
**http://localhost:8080/swagger-ui.html**

## API Endpoints (через Gateway)
- `GET /api/v1/items` — каталог скинов
- `POST /api/v1/orders` — создание заказа
- `POST /api/v1/wallets` — создание кошелька
- `GET /oauth2/authorization/steam` — вход через Steam

## Стек технологий

- **Java 21**
- **Spring Boot 4.1**
- **Spring Cloud** (Eureka, Gateway, OpenFeign)
- **Spring Data JPA / Hibernate**
- **MySQL 8.4**
- **Docker / Docker Compose**
- **JWT / OAuth2 (Steam)**
- **Swagger / OpenAPI 3**
- **GitHub Actions (CI/CD)** + **Self-hosted Runner**
