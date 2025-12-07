from fastapi import FastAPI, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
import psycopg
from psycopg.rows import dict_row
import os
from dotenv import load_dotenv

load_dotenv()

app = FastAPI(
    title="Spam Filter Crowdsourcing API",
    version="1.0.0",
    description="API для веб-платформы краудсорсинга проверки спам-фильтров"
)


# Подключение к PostgreSQL
def get_db_connection():
    """Создание подключения к PostgreSQL"""
    return psycopg.connect(
        conninfo=os.getenv("DATABASE_URL"),
        row_factory=dict_row,
        autocommit=False
    )


def get_db():
    """Dependency для получения соединения с БД"""
    conn = get_db_connection()
    try:
        yield conn
    finally:
        conn.close()


# Инициализация базы данных
@app.on_event("startup")
def init_db():
    """Проверка и добавление базовых данных"""
    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        # ТОЛЬКО добавляем данные, если таблицы пустые
        # 1. UserTypes
        cursor.execute('SELECT COUNT(*) FROM "UserTypes"')
        if cursor.fetchone()['count'] == 0:
            cursor.execute('INSERT INTO "UserTypes" (encode) VALUES (%s), (%s)', ('User', 'Developer'))

        # 2. ConfirmedTypes
        cursor.execute('SELECT COUNT(*) FROM "ConfirmedTypes"')
        if cursor.fetchone()['count'] == 0:
            cursor.execute('''
                INSERT INTO "ConfirmedTypes" (description) VALUES 
                (%s), (%s), (%s), (%s)
            ''', ('Не проверено', 'На рассмотрении', 'Ошибочное заполнение', 'Подтверждено'))

        # 3. MessageTypes
        cursor.execute('SELECT COUNT(*) FROM "MessageTypes"')
        if cursor.fetchone()['count'] == 0:
            cursor.execute('INSERT INTO "MessageTypes" (description) VALUES (%s)', ('Спам',))

        # 4. Users - первый пользователь (если его нет)
        cursor.execute('SELECT COUNT(*) FROM "Users" WHERE login = %s', ('login',))
        if cursor.fetchone()['count'] == 0:
            cursor.execute(
                'INSERT INTO "Users" (type, login, password) VALUES (%s, %s, %s)',
                (1, 'login', 'password')
            )

        conn.commit()
        print("✅ База данных проверена, начальные данные добавлены")

    except Exception as e:
        conn.rollback()
        print(f"⚠️ Предупреждение при инициализации: {e}")
        # Не прерываем работу приложения, возможно БД уже инициализирована
    finally:
        conn.close()


# Pydantic модели (схемы)
class UserCreate(BaseModel):
    type: int
    login: str
    password: str


class UserResponse(BaseModel):
    ID: int
    type: int
    login: str


class UserLogin(BaseModel):
    login: str
    password: str


class MessageCreate(BaseModel):
    fromuser: int
    tofilter: int
    status: int
    status2: int
    confirmed: int


class MessageResponse(BaseModel):
    ID: int
    fromuser: int
    tofilter: int
    status: int
    status2: int
    confirmed: int


class FilterCreate(BaseModel):
    developer: int
    messagetype: int
    description: str
    URL: str


class FilterResponse(BaseModel):
    ID: int
    developer: int
    messagetype: int
    description: str
    URL: str


# ================ ЭНДПОИНТЫ ДЛЯ ПОЛЬЗОВАТЕЛЕЙ ================

@app.get("/users", response_model=List[UserResponse])
def get_users(db: psycopg.Connection = Depends(get_db)):
    """Получить всех пользователей (без паролей)"""
    with db.cursor() as cursor:
        cursor.execute('SELECT "ID", type, login FROM "Users"')
        return cursor.fetchall()


@app.get("/users/{user_id}", response_model=UserResponse)
def get_user(user_id: int, db: psycopg.Connection = Depends(get_db)):
    """Получить пользователя по ID"""
    with db.cursor() as cursor:
        cursor.execute('SELECT "ID", type, login FROM "Users" WHERE "ID" = %s', (user_id,))
        user = cursor.fetchone()
        if not user:
            raise HTTPException(status_code=404, detail="Пользователь не найден")
        return user


@app.post("/users", response_model=UserResponse)
def create_user(user: UserCreate, db: psycopg.Connection = Depends(get_db)):
    """Создать нового пользователя"""
    with db.cursor() as cursor:
        try:
            cursor.execute(
                'INSERT INTO "Users" (type, login, password) VALUES (%s, %s, %s) RETURNING "ID", type, login',
                (user.type, user.login, user.password)
            )
            new_user = cursor.fetchone()
            db.commit()
            return new_user
        except psycopg.IntegrityError:
            db.rollback()
            raise HTTPException(status_code=400, detail="Логин уже существует")
        except Exception as e:
            db.rollback()
            raise HTTPException(status_code=500, detail=str(e))


@app.post("/users/login")
def login_user(login_data: UserLogin, db: psycopg.Connection = Depends(get_db)):
    """Проверка авторизации пользователя"""
    with db.cursor() as cursor:
        cursor.execute(
            'SELECT "ID", type, login FROM "Users" WHERE login = %s AND password = %s',
            (login_data.login, login_data.password)
        )
        user = cursor.fetchone()

        if user:
            return {
                "success": True,
                "message": "Авторизация успешна",
                "user": user
            }
        else:
            return {
                "success": False,
                "message": "Неверный логин или пароль"
            }


# ================ ЭНДПОИНТЫ ДЛЯ СООБЩЕНИЙ ================

@app.get("/messages", response_model=List[MessageResponse])
def get_messages(db: psycopg.Connection = Depends(get_db)):
    """Получить все сообщения"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "Messages"')
        return cursor.fetchall()


@app.get("/messages/{message_id}", response_model=MessageResponse)
def get_message(message_id: int, db: psycopg.Connection = Depends(get_db)):
    """Получить сообщение по ID"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "Messages" WHERE "ID" = %s', (message_id,))
        message = cursor.fetchone()
        if not message:
            raise HTTPException(status_code=404, detail="Сообщение не найдено")
        return message


@app.post("/messages", response_model=MessageResponse)
def create_message(message: MessageCreate, db: psycopg.Connection = Depends(get_db)):
    """Создать новое сообщение"""
    with db.cursor() as cursor:
        try:
            cursor.execute(
                '''INSERT INTO "Messages" (fromuser, tofilter, status, status2, confirmed) 
                   VALUES (%s, %s, %s, %s, %s) RETURNING *''',
                (message.fromuser, message.tofilter, message.status, message.status2, message.confirmed)
            )
            new_message = cursor.fetchone()
            db.commit()

            # Обновляем статистику пользователя
            update_user_scoreboard(db, message.fromuser)

            return new_message
        except Exception as e:
            db.rollback()
            raise HTTPException(status_code=500, detail=str(e))


@app.patch("/messages/{message_id}")
def update_message_status(
        message_id: int,
        status2: Optional[int] = None,
        confirmed: Optional[int] = None,
        db: psycopg.Connection = Depends(get_db)
):
    """Обновить статус сообщения (разработчик проверяет)"""
    with db.cursor() as cursor:
        try:
            updates = []
            params = []

            if status2 is not None:
                updates.append('status2 = %s')
                params.append(status2)

            if confirmed is not None:
                updates.append('confirmed = %s')
                params.append(confirmed)

            if not updates:
                raise HTTPException(status_code=400, detail="Нет данных для обновления")

            params.append(message_id)

            query = f'UPDATE "Messages" SET {", ".join(updates)} WHERE "ID" = %s RETURNING fromuser'
            cursor.execute(query, params)

            result = cursor.fetchone()
            if not result:
                raise HTTPException(status_code=404, detail="Сообщение не найдено")

            db.commit()

            # Обновляем статистику пользователя
            update_user_scoreboard(db, result['fromuser'])

            return {"success": True, "message": "Статус обновлен"}

        except Exception as e:
            db.rollback()
            raise HTTPException(status_code=500, detail=str(e))


# ================ ЭНДПОИНТЫ ДЛЯ ФИЛЬТРОВ ================

@app.get("/filters", response_model=List[FilterResponse])
def get_filters(db: psycopg.Connection = Depends(get_db)):
    """Получить все фильтры"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "Filter"')
        return cursor.fetchall()


@app.post("/filters", response_model=FilterResponse)
def create_filter(filter_data: FilterCreate, db: psycopg.Connection = Depends(get_db)):
    """Создать новый фильтр"""
    with db.cursor() as cursor:
        try:
            cursor.execute(
                '''INSERT INTO "Filter" (developer, messagetype, description, URL) 
                   VALUES (%s, %s, %s, %s) RETURNING *''',
                (filter_data.developer, filter_data.messagetype,
                 filter_data.description, filter_data.URL)
            )
            new_filter = cursor.fetchone()
            db.commit()
            return new_filter
        except Exception as e:
            db.rollback()
            raise HTTPException(status_code=500, detail=str(e))


# ================ ВСПОМОГАТЕЛЬНЫЕ ЭНДПОИНТЫ ================

@app.get("/message-types")
def get_message_types(db: psycopg.Connection = Depends(get_db)):
    """Получить типы сообщений"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "MessageTypes"')
        return cursor.fetchall()


@app.get("/confirmed-types")
def get_confirmed_types(db: psycopg.Connection = Depends(get_db)):
    """Получить типы подтверждения"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "ConfirmedTypes"')
        return cursor.fetchall()


@app.get("/user-types")
def get_user_types(db: psycopg.Connection = Depends(get_db)):
    """Получить типы пользователей"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "UserTypes"')
        return cursor.fetchall()


@app.get("/scoreboard/{user_id}")
def get_user_scoreboard(user_id: int, db: psycopg.Connection = Depends(get_db)):
    """Получить статистику пользователя"""
    with db.cursor() as cursor:
        cursor.execute('SELECT * FROM "Scoreboard" WHERE "ID" = %s', (user_id,))
        scoreboard = cursor.fetchone()

        if not scoreboard:
            # Если нет записи, создаем пустую
            return {
                "ID": user_id,
                "allmsg": 0,
                "succesfullmsg": 0,
                "confirmedmsg": 0
            }

        return scoreboard


# ================ ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ================

def update_user_scoreboard(db: psycopg.Connection, user_id: int):
    """Обновить статистику пользователя"""
    with db.cursor() as cursor:
        # Подсчитываем статистику
        cursor.execute('''
            SELECT 
                COUNT(*) as allmsg,
                SUM(CASE WHEN status = status2 THEN 1 ELSE 0 END) as succesfullmsg,
                SUM(CASE WHEN confirmed = 4 THEN 1 ELSE 0 END) as confirmedmsg
            FROM "Messages" 
            WHERE fromuser = %s
        ''', (user_id,))

        stats = cursor.fetchone()

        if stats['allmsg'] is None:
            stats = {'allmsg': 0, 'succesfullmsg': 0, 'confirmedmsg': 0}

        # Обновляем или создаем запись
        cursor.execute('''
            INSERT INTO "Scoreboard" ("ID", allmsg, succesfullmsg, confirmedmsg)
            VALUES (%s, %s, %s, %s)
            ON CONFLICT ("ID") DO UPDATE SET
                allmsg = EXCLUDED.allmsg,
                succesfullmsg = EXCLUDED.succesfullmsg,
                confirmedmsg = EXCLUDED.confirmedmsg
        ''', (user_id, stats['allmsg'], stats['succesfullmsg'], stats['confirmedmsg']))

        db.commit()


# ================ КОРНЕВЫЕ ЭНДПОИНТЫ ================

@app.get("/")
def root():
    return {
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


@app.get("/health")
def health_check(db: psycopg.Connection = Depends(get_db)):
    """Проверка работоспособности API и БД"""
    try:
        with db.cursor() as cursor:
            cursor.execute("SELECT 1")
            return {
                "status": "healthy",
                "database": "PostgreSQL connected",
                "tables": [
                    "Users", "UserTypes", "Messages", "MessageTypes",
                    "Filter", "ConfirmedTypes", "Scoreboard"
                ]
            }
    except Exception as e:
        return {"status": "unhealthy", "error": str(e)}