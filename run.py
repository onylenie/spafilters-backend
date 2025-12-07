import uvicorn

if __name__ == "__main__":
    print("=" * 50)
    print("🚀 API для проверки спам-фильтров (SQLite)")
    print("🌐 http://127.0.0.1:8000")
    print("📚 http://127.0.0.1:8000/docs")
    print("=" * 50)

    uvicorn.run(
        "app.main:app",
        host="127.0.0.1",
        port=8000,
        reload=True
    )