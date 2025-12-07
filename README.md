# 📚 Документация API для Spam Filter Crowdsourcing Platform

## 📋 Общая информация

**Базовый URL:** `http://localhost:8000`  
**Формат данных:** JSON  
**База данных:** PostgreSQL с автоинкрементными полями

---

## 📊 Схема базы данных

### Таблицы и их назначение:
1. **UserTypes** — типы пользователей (User/Developer)
2. **Users** — зарегистрированные пользователи
3. **MessageTypes** — типы сообщений (пока только "Спам")
4. **Filter** — фильтры, созданные разработчиками
5. **ConfirmedTypes** — статусы подтверждения сообщений
6. **Messages** — сообщения от пользователей к фильтрам
7. **Scoreboard** — статистика пользователей

---

## 🚀 Эндпоинты API

### 🏠 Корневой эндпоинт

#### `GET /`
**Описание:** Информация о API и список доступных эндпоинтов  
**Ответ:**
```json
{
  "message": "API для краудсорсинга проверки спам-фильтров",
  "endpoints": {
    "users": "/users - GET/POST",
    "login": "/users/login - POST",
    "messages": "/messages - GET/POST",
    "filters": "/filters - GET/POST",
    "message_types": "/message-types - GET",
    "confirmed_types": "/confirmed-types - GET",
    "user_types": "/user-types - GET",
    "scoreboard": "/scoreboard/{user_id} - GET",
    "docs": "/docs"
  }
}
```

#### `GET /health`
**Описание:** Проверка работоспособности API и подключения к БД  
**Ответ:**
```json
{
  "status": "healthy",
  "database": "PostgreSQL connected",
  "tables": ["Users", "UserTypes", "Messages", "MessageTypes", "Filter", "ConfirmedTypes", "Scoreboard"]
}
```

---

## 👥 Пользователи (Users)

### `GET /users`
**Описание:** Получить список всех пользователей (без паролей)  
**Ответ:** Массив объектов User
```json
[
  {
    "ID": 1,
    "type": 1,
    "login": "login"
  }
]
```

### `GET /users/{user_id}`
**Описание:** Получить информацию о конкретном пользователе  
**Параметры пути:**
- `user_id` (integer, required) - ID пользователя

**Ответ:**
```json
{
  "ID": 1,
  "type": 1,
  "login": "login"
}
```

**Ошибки:**
- `404` - Пользователь не найден

### `POST /users`
**Описание:** Создать нового пользователя  
**Тело запроса:**
```json
{
  "type": 1,
  "login": "new_user",
  "password": "password123"
}
```
**Примечание:** Поле `type`: 1 = User, 2 = Developer

**Ответ:** Созданный пользователь (без пароля)
```json
{
  "ID": 2,
  "type": 1,
  "login": "new_user"
}
```

**Ошибки:**
- `400` - Логин уже существует
- `500` - Внутренняя ошибка сервера

### `POST /users/login`
**Описание:** Проверка авторизации пользователя  
**Тело запроса:**
```json
{
  "login": "login",
  "password": "password"
}
```

**Ответ (успех):**
```json
{
  "success": true,
  "message": "Авторизация успешна",
  "user": {
    "ID": 1,
    "type": 1,
    "login": "login"
  }
}
```

**Ответ (ошибка):**
```json
{
  "success": false,
  "message": "Неверный логин или пароль"
}
```

---

## 📨 Сообщения (Messages)

### `GET /messages`
**Описание:** Получить все сообщения  
**Ответ:** Массив объектов Message
```json
[
  {
    "ID": 1,
    "fromuser": 1,
    "tofilter": 1,
    "status": 0,
    "status2": 0,
    "confirmed": 1
  }
]
```

**Поля:**
- `status` - выбор пользователя (0 = не спам, 1 = спам)
- `status2` - проверка разработчика (0 = не спам, 1 = спам)
- `confirmed` - статус подтверждения (ID из ConfirmedTypes)

### `GET /messages/{message_id}`
**Описание:** Получить конкретное сообщение  
**Параметры пути:**
- `message_id` (integer, required) - ID сообщения

**Ответ:** Объект Message

**Ошибки:**
- `404` - Сообщение не найдено

### `POST /messages`
**Описание:** Создать новое сообщение  
**Тело запроса:**
```json
{
  "fromuser": 1,
  "tofilter": 1,
  "status": 1,
  "status2": 0,
  "confirmed": 1
}
```

**Примечания:**
- `fromuser` - ID пользователя, отправившего сообщение
- `tofilter` - ID фильтра, к которому обращение
- `status` и `status2` должны быть 0 или 1
- `confirmed` должен быть 1, 2, 3 или 4

**Ответ:** Созданное сообщение
```json
{
  "ID": 1,
  "fromuser": 1,
  "tofilter": 1,
  "status": 1,
  "status2": 0,
  "confirmed": 1
}
```

**Ошибки:**
- `500` - Внутренняя ошибка сервера

### `PATCH /messages/{message_id}`
**Описание:** Разработчик проверяет и обновляет статус сообщения  
**Параметры пути:**
- `message_id` (integer, required) - ID сообщения

**Параметры запроса (query parameters):**
- `status2` (integer, optional) - 0 или 1
- `confirmed` (integer, optional) - 1, 2, 3 или 4

**Пример запроса:**
```
PATCH /messages/1?status2=1&confirmed=4
```

**Ответ:**
```json
{
  "success": true,
  "message": "Статус обновлен"
}
```

**Ошибки:**
- `400` - Нет данных для обновления
- `404` - Сообщение не найдено
- `500` - Внутренняя ошибка сервера

---

## 🔧 Фильтры (Filters)

### `GET /filters`
**Описание:** Получить все фильтры  
**Ответ:** Массив объектов Filter
```json
[
  {
    "ID": 1,
    "developer": 1,
    "messagetype": 1,
    "description": "Мой спам-фильтр",
    "URL": "https://example.com/filter"
  }
]
```

### `POST /filters`
**Описание:** Создать новый фильтр (разработчик)  
**Тело запроса:**
```json
{
  "developer": 1,
  "messagetype": 1,
  "description": "Новый спам-фильтр",
  "URL": "https://example.com/myfilter"
}
```

**Ответ:** Созданный фильтр
```json
{
  "ID": 1,
  "developer": 1,
  "messagetype": 1,
  "description": "Новый спам-фильтр",
  "URL": "https://example.com/myfilter"
}
```

---

## 📊 Справочные данные

### `GET /message-types`
**Описание:** Получить типы сообщений  
**Ответ:**
```json
[
  {
    "ID": 1,
    "description": "Спам"
  }
]
```

### `GET /confirmed-types`
**Описание:** Получить статусы подтверждения  
**Ответ:**
```json
[
  {
    "ID": 1,
    "description": "Не проверено"
  },
  {
    "ID": 2,
    "description": "На рассмотрении"
  },
  {
    "ID": 3,
    "description": "Ошибочное заполнение"
  },
  {
    "ID": 4,
    "description": "Подтверждено"
  }
]
```

### `GET /user-types`
**Описание:** Получить типы пользователей  
**Ответ:**
```json
[
  {
    "ID": 1,
    "encode": "User"
  },
  {
    "ID": 2,
    "encode": "Developer"
  }
]
```

### `GET /scoreboard/{user_id}`
**Описание:** Получить статистику пользователя  
**Параметры пути:**
- `user_id` (integer, required) - ID пользователя

**Ответ:**
```json
{
  "ID": 1,
  "allmsg": 10,
  "succesfullmsg": 8,
  "confirmedmsg": 6
}
```

**Поля:**
- `allmsg` - всего сообщений от пользователя
- `succesfullmsg` - сообщений, где `status == status2`
- `confirmedmsg` - подтвержденных сообщений (`confirmed == 4`)

---

## 🔄 Рабочий процесс использования API

### 1. Регистрация пользователя
```bash
POST /users
{
  "type": 1,
  "login": "user1",
  "password": "pass123"
}
```

### 2. Авторизация (опционально, в текущей версии без JWT)
```bash
POST /users/login
{
  "login": "user1",
  "password": "pass123"
}
```

### 3. Разработчик создает фильтр
```bash
POST /filters
{
  "developer": 2,
  "messagetype": 1,
  "description": "Фильтр для проверки спама",
  "URL": "http://myfilter.com"
}
```

### 4. Пользователь отправляет сообщение
```bash
POST /messages
{
  "fromuser": 1,
  "tofilter": 1,
  "status": 1,
  "status2": 0,
  "confirmed": 1
}
```

### 5. Разработчик проверяет сообщение
```bash
PATCH /messages/1?status2=1&confirmed=4
```

### 6. Просмотр статистики
```bash
GET /scoreboard/1
```

---

## ⚠️ Коды состояния HTTP

- `200` - Успешный запрос
- `201` - Успешно создан (для POST)
- `400` - Неверный запрос (валидация, дубликат)
- `404` - Ресурс не найден
- `500` - Внутренняя ошибка сервера

---

## 🛠️ Примеры использования c curl

### Создание пользователя:
```bash
curl -X POST "http://localhost:8000/users" \
  -H "Content-Type: application/json" \
  -d '{"type": 1, "login": "testuser", "password": "test123"}'
```

### Создание сообщения:
```bash
curl -X POST "http://localhost:8000/messages" \
  -H "Content-Type: application/json" \
  -d '{"fromuser": 1, "tofilter": 1, "status": 1, "status2": 0, "confirmed": 1}'
```

### Обновление статуса сообщения:
```bash
curl -X PATCH "http://localhost:8000/messages/1?status2=1&confirmed=4"
```

### Получение статистики:
```bash
curl "http://localhost:8000/scoreboard/1"
```

---

## 📝 Примечания

1. **Все POST/PATCH запросы** требуют заголовок `Content-Type: application/json`
2. **Пароли хранятся открыто** - в production нужно добавить хеширование
3. **Нет JWT авторизации** - в текущей версии авторизация через простую проверку логина/пароля
4. **База данных автоматически инициализируется** при первом запуске с тестовыми данными

---

## 🔗 Полезные ссылки

- **Swagger документация:** `http://localhost:8000/docs`
- **ReDoc документация:** `http://localhost:8000/redoc`
- **Исходная схема БД:** `database.sql`


## 🗄️ Настройка базы данных PostgreSQL

### Предварительные требования
1. **Установите PostgreSQL** (версия 16+ рекомендуется)
   - [Скачать PostgreSQL](https://www.postgresql.org/download/)
   - При установке запомните пароль пользователя `postgres`

2. **Убедитесь, что PostgreSQL запущен:**
   ```bash
   # Windows: проверьте службу "PostgreSQL" в services.msc
   # Или через командную строку:
   net start postgresql
   
   # Linux/Mac:
   sudo systemctl status postgresql
   ```

### Шаг 1: Импорт схемы базы данных

В проекте уже есть файл `database.sql` с полной схемой БД и тестовыми данными.

**Для импорта выполните:**

```bash
# Windows (измените путь если PostgreSQL установлен в другое место)
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -U postgres -d SpamFilters -f database.sql

# Linux/Mac
psql -U postgres -d SpamFilters -f database.sql
```

**Или вручную через psql:**
```sql
-- 1. Подключитесь к PostgreSQL
psql -U postgres

-- 2. Создайте базу данных (если еще не создана)
CREATE DATABASE "SpamFilters";

-- 3. Подключитесь к базе данных
\c "SpamFilters"

-- 4. Выполните SQL скрипт
\i database.sql
```

### Шаг 2: Проверка импорта

После импорта проверьте, что таблицы созданы:

```sql
-- Подключитесь к базе SpamFilters
psql -U postgres -d SpamFilters

-- Просмотрите список таблиц
\dt

-- Должны отобразиться 7 таблиц:
-- "ConfirmedTypes", "Filter", "MessageTypes", 
-- "Messages", "Scoreboard", "UserTypes", "Users"

-- Проверьте начальные данные
SELECT * FROM "UserTypes";
SELECT * FROM "ConfirmedTypes";
SELECT * FROM "MessageTypes";
SELECT * FROM "Users";
```

### Шаг 3: Настройка подключения в API

1. **Создайте файл `.env` на основе шаблона:**
   ```bash
   cp .env.example .env
   ```

2. **Отредактируйте `.env` файл:**
   ```env
   # Формат: postgresql://username:password@host:port/database_name
   DATABASE_URL=postgresql://postgres:ваш_пароль@localhost:5432/SpamFilters
   ```
   
   **Важно:** Замените `ваш_пароль` на пароль, который вы установили при инсталляции PostgreSQL.

### Структура базы данных

После импорта `database.sql` создаются следующие таблицы:

#### 1. **UserTypes** - типы пользователей
```sql
"ID" | encode
-----|--------
   1 | User
   2 | Developer
```

#### 2. **Users** - пользователи (автоинкремент ID)
```sql
"ID" | type | login | password
-----|------|-------|---------
   1 |    1 | login | password
```

#### 3. **MessageTypes** - типы сообщений
```sql
"ID" | description
-----|------------
   1 | Спам
```

#### 4. **Filter** - фильтры разработчиков
```sql
"ID" | developer | messagetype | description | URL
```

#### 5. **ConfirmedTypes** - статусы подтверждения
```sql
"ID" | description
-----|-------------------
   1 | Не проверено
   2 | На рассмотрении
   3 | Ошибочное заполнение
   4 | Подтверждено
```

#### 6. **Messages** - сообщения пользователей
```sql
"ID" | fromuser | tofilter | status | status2 | confirmed
```
- `status` - выбор пользователя (0 = не спам, 1 = спам)
- `status2` - проверка разработчика (0 = не спам, 1 = спам)
- `confirmed` - статус из ConfirmedTypes

#### 7. **Scoreboard** - статистика
```sql
"ID" | allmsg | succesfullmsg | confirmedmsg
```

### Автоматическая инициализация

При первом запуске API автоматически проверяет наличие таблиц и добавляет недостающие данные. Если таблицы уже существуют (после импорта `database.sql`), API только проверяет подключение.

### Устранение проблем с БД

#### Проблема: "Ошибка подключения"
```
psycopg.OperationalError: connection to server at "localhost" (::1), port 5432 failed
```
**Решение:**
1. Проверьте, запущен ли PostgreSQL
2. Проверьте пароль в `.env` файле
3. Проверьте имя базы данных: должно быть `SpamFilters`

#### Проблема: "База данных не существует"
```
psycopg.errors.InvalidCatalogName: database "SpamFilters" does not exist
```
**Решение:** Создайте базу данных:
```sql
CREATE DATABASE "SpamFilters";
```

#### Проблема: "Отказано в доступе"
```
psycopg.errors.InvalidPassword: password authentication failed for user "postgres"
```
**Решение:** Укажите правильный пароль в `.env` файле.