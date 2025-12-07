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
