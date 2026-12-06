#!/bin/sh
# Сборка Project1.exe (Win32, 32-bit) кросс-компилятором Zig.
# Требуется Python-пакет ziglang:  pip install ziglang
# Запуск: sh build.sh
set -e
cd "$(dirname "$0")"
ZIG="python3 -m ziglang"
$ZIG cc -target x86-windows-gnu -O2 -municode \
    -o ../Project1.exe \
    win32.c db.c main.c \
    -lcomctl32 -lole32 -loleaut32 -luuid -lgdi32 -luser32 -lshell32 \
    -Wl,--subsystem,windows
echo "OK: Project1.exe (в корне проекта)"
