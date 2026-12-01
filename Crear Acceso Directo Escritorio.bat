@echo off
cd /d "%~dp0"
echo [*] Creando icono de acceso directo en el Escritorio...
node scripts/create-desktop-shortcut.mjs
if errorlevel 1 (
    echo [ERROR] Asegurese de tener Node.js instalado.
) else (
    echo [LISTO] Ya tienes el icono "MotoTaller POS" en tu Escritorio.
)
pause
