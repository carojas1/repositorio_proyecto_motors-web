@echo off
REM ===================================================
REM Script todo-en-uno para PostgreSQL + init.sql
REM ===================================================

SET PG_HOME=C:\Users\Usuario\Desktop\ejecutables\ejecutables\postgres

SET DATA_DIR=%PG_HOME%\data
SET INIT_FILE=%PG_HOME%\init.sql
SET LOG_FILE=%PG_HOME%\logfile
SET PORT=5433
SET PG_USER=postgres
SET PG_PASSWORD=atlas
SET DB_NAME=gmotors

echo =========================================
echo Comprobando si la carpeta de datos existe...
echo =========================================

IF NOT EXIST "%DATA_DIR%" (
    mkdir "%DATA_DIR%"
)

REM ===================================================
REM Inicializar cluster si está vacío
REM ===================================================
set EMPTY=true
for %%i in ("%DATA_DIR%\*") do set EMPTY=false

if "%EMPTY%"=="true" (
    echo La carpeta de datos esta vacia, inicializando cluster...
    "%PG_HOME%\bin\initdb.exe" -D "%DATA_DIR%" -U %PG_USER% -A trust
) else (
    echo La carpeta de datos ya tiene contenido, se asume cluster inicializado
)

REM ===================================================
REM Iniciar servidor PostgreSQL
REM ===================================================
echo Iniciando PostgreSQL en el puerto %PORT%...
"%PG_HOME%\bin\pg_ctl.exe" -D "%DATA_DIR%" -l "%LOG_FILE%" -o "-p %PORT%" start
timeout /t 5 /nobreak >nul

REM ===================================================
REM Verificar si la base de datos ya existe
REM ===================================================
echo Verificando si la base de datos %DB_NAME% existe...
"%PG_HOME%\bin\psql.exe" -U %PG_USER% -p %PORT% -h localhost -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='%DB_NAME%';" > db_exists.txt

set /p DB_EXISTE=<db_exists.txt
del db_exists.txt

if "%DB_EXISTE%"=="1" (
    echo La base de datos %DB_NAME% ya existe, no se ejecutará init.sql.
) else (
    echo La base de datos no existe, creando %DB_NAME%...
    "%PG_HOME%\bin\psql.exe" -U %PG_USER% -p %PORT% -h localhost -d postgres -c "CREATE DATABASE %DB_NAME%;"
    
    echo Ejecutando script de inicializacion init.sql...
    "%PG_HOME%\bin\psql.exe" -U %PG_USER% -p %PORT% -h localhost -d %DB_NAME% -f "%INIT_FILE%"
)

echo =========================================
echo PostgreSQL listo. Servidor en marcha.
echo =========================================
pause




