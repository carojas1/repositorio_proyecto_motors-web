@echo off
chcp 65001 >nul
title GMotors - Orquestador de Servicios
color 0B

echo.
echo ====================================================
echo       GMotors - Orquestador de Servicios
echo ====================================================
echo.
echo Iniciando todos los servicios en segundo plano...
echo.

REM Ir a la carpeta ejecutables
cd /d "%~dp0"

REM Crear archivo VBS para ejecutar sin consola visible
set "vbs=%temp%\run_hidden.vbs"
(
    echo Set objShell = CreateObject("WScript.Shell"^)
    echo strPath = WScript.Arguments.Item(0^)
    echo objShell.Run strPath, 0, False
) > "%vbs%"

REM Iniciar Angular en segundo plano
if exist "start_angular.bat" (
    echo [1/4] Iniciando Angular...
    cscript.exe //nologo "%vbs%" "%cd%\start_angular.bat"
    timeout /t 1 >nul
) else (
    echo [1/4] ⚠️  start_angular.bat no encontrado
)

REM Iniciar PostgreSQL en segundo plano
if exist "start_postgres.bat" (
    echo [2/4] Iniciando PostgreSQL...
    cscript.exe //nologo "%vbs%" "%cd%\start_postgres.bat"
    timeout /t 1 >nul
) else (
    echo [2/4] ⚠️  start_postgres.bat no encontrado
)

REM Iniciar Spring en segundo plano
if exist "start_spring.bat" (
    echo [3/4] Iniciando Spring...
    cscript.exe //nologo "%vbs%" "%cd%\start_spring.bat"
    timeout /t 1 >nul
) else (
    echo [3/4] ⚠️  start_spring.bat no encontrado
)

REM Iniciar Flask en segundo plano
if exist "servidorFlask\run.bat" (
    echo [4/4] Iniciando Flask...
    cscript.exe //nologo "%vbs%" "%cd%\servidorFlask\run.bat"
) else (
    echo [4/4] ❌ servidorFlask\run.bat no encontrado
)

REM Limpiar archivo VBS temporal
del "%vbs%" >nul 2>&1

echo.
echo ====================================================
echo Todos los servicios han sido iniciados
echo ====================================================
echo.
echo Servicios activos (en segundo plano):
echo   - Angular en http://localhost:4200
echo   - PostgreSQL en localhost:5432
echo   - Spring en http://localhost:8080
echo   - Flask en http://localhost:5000
echo.
echo ====================================================
echo.
echo Presiona "S" para detener todos los servicios
echo Presiona cualquier otra tecla para mantener activos
echo.

:menu
set /p opcion="Opción (S/otro): "

if /i "%opcion%"=="S" (
    echo.
    echo Cerrando todos los servicios...
    echo.
    
    REM Cerrar procesos de Node (Angular)
    taskkill /IM node.exe /F >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ Angular cerrado
    )
    
    REM Cerrar PostgreSQL
    taskkill /IM postgres.exe /F >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ PostgreSQL cerrado
    )
    
    REM Cerrar Java (Spring)
    taskkill /IM java.exe /F >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ Spring cerrado
    )
    
    REM Cerrar Python (Flask)
    taskkill /IM python.exe /F >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ Flask cerrado
    )
    
    echo.
    echo ====================================================
    echo Todos los servicios han sido detenidos
    echo ====================================================
    echo.
    pause
    exit /b 0
) else (
    echo.
    echo Los servicios siguen activos
    echo.
    goto menu
)