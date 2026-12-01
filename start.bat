@echo off
setlocal enabledelayedexpansion
title MotoTaller - Sistema de Gestion POS

echo ============================================================
echo           MOTOTALLER - SISTEMA DE GESTION POS
echo       (Inventario, Ventas POS, Taller y Contabilidad)
echo ============================================================
echo.

cd /d "%~dp0"

REM 1. Crear archivo .env si no existe
if not exist ".env" (
    echo [*] Creando archivo de configuracion .env
    copy ".env.example" ".env" >nul 2>nul
)

REM 2. Crear carpeta de uploads si no existe
if not exist "uploads" (
    mkdir "uploads" >nul 2>nul
)

REM 3. Verificar que Node.js este instalado
where node >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Node.js no esta instalado o no se encuentra en el PATH.
    echo Por favor instale Node.js v20+ desde https://nodejs.org
    pause
    exit /b 1
)

REM 4. Instalar dependencias si es un computador nuevo (sin node_modules)
if not exist "node_modules" (
    echo [*] Primer inicio detectado en este equipo. Instalando dependencias...
    echo     Esto puede tardar 1-2 minutos, por favor espere...
    call npm install
    if errorlevel 1 (
        echo [ERROR] No se pudieron instalar las dependencias con npm install.
        pause
        exit /b 1
    )
)

REM 5. Crear base de datos e inicializar usuarios si no existe prisma\dev.db
if not exist "prisma\dev.db" (
    echo [*] Base de datos no encontrada. Creando esquema SQLite y usuarios iniciales...
    call npx prisma db push
    call npx tsx prisma/seed.ts
)

REM 6. Sincronizar Prisma si hace falta
echo [*] Sincronizando modelo de base de datos...
call npx prisma generate >nul 2>&1

REM 7. Generar o verificar certificados SSL locales para la IP de este computador
call node scripts/generate-cert.mjs >nul 2>&1

REM 8. Iniciar Servidor y Tunel Seguro
call node scripts/start-all.mjs

pause
