#!/data/data/com.termux/files/usr/bin/bash

set -e

WINE="$HOME/winlator-app/wine-10.10-src"
BACKUP="$HOME/vortekmemory-backups"

mkdir -p "$BACKUP"

DATE=$(date +%Y%m%d-%H%M%S)

tar -czf "$BACKUP/wine-10.10-$DATE.tar.gz" \
-C "$WINE" \
dlls/kernelbase/memory.c \
dlls/kernel32/heap.c \
dlls/kernelbase/Makefile.in

echo "[OK] Backup criado em:"
echo "$BACKUP/wine-10.10-$DATE.tar.gz"
