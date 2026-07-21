@echo off
echo ============================================
echo   FleetFlow Backend Setup
echo ============================================
echo.

cd /d "%~dp0"

echo [1/4] Installing Python dependencies...
pip install -r requirements.txt
echo.

echo [2/4] Running migrations...
python manage.py makemigrations accounts companies vehicles drivers trips fuel maintenance tracking expenses notifications ai_features
python manage.py migrate
echo.

echo [3/4] Creating demo users...
python manage.py seed_demo_users
echo.

echo [4/4] Setup complete!
echo.
echo To start the backend server (with WebSocket support):
echo   daphne -b 0.0.0.0 -p 8000 fms_backend.asgi:application
echo.
echo Or for HTTP-only (no WebSocket):
echo   python manage.py runserver
echo.
echo The API will be available at: http://localhost:8000/api/v1/
echo.
pause
