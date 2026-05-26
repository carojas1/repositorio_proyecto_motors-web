@echo off
chcp 65001 >nul
title Servidor GMotors - Detección de Placas
color 0A

echo.
echo ===============================
echo Servidor GMotors
echo Detección de Placas de Motos
echo ===============================
echo.

cd /d "%~dp0"

REM Verifica si existe el modelo
if not exist "models\best.pt" (
    echo ❌ ERROR: best.pt no encontrado
    pause
    exit /b 1
)

REM Verifica si existe requirements.txt
if not exist "requirements.txt" (
    echo ❌ ERROR: requirements.txt no encontrado
    pause
    exit /b 1
)

REM Verifica si el venv existe, si no lo crea
if not exist "venv" (
    echo ⏳ Creando virtual environment...
    python -m venv venv
    if not exist "venv\Scripts\python.exe" (
        echo ❌ ERROR: No se pudo crear venv
        echo Verifica que Python esté instalado
        pause
        exit /b 1
    )
    echo ✓ Virtual environment creado
    echo.
)

echo ⏳ Instalando dependencias...
echo.

python -m pip install --upgrade pip
python -m pip install -r requirements.txt

if errorlevel 1 (
    echo ❌ ERROR: No se pudieron instalar las dependencias
    pause
    exit /b 1
)

echo.
echo ✓ Dependencias listas
echo ✓ Iniciando servidor en http://0.0.0.0:5000
echo.
echo Presiona Ctrl+C para detener
echo.

python main.py

pause