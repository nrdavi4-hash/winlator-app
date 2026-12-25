#!/data/data/com.termux/files/usr/bin/bash

set -e

ROOT="$HOME/winlator-app"
WINE="$ROOT/wine-10.10-src"

echo "=================================="
echo "       VORTEKMEMORY 1.0"
echo "       PREPARACAO WINE 10.10"
echo "=================================="

if [ ! -d "$WINE/dlls/kernelbase" ]; then
    echo "[ERRO] Fontes do Wine 10.10 nao encontrados."
    exit 1
fi

echo "[OK] Fontes Wine encontrados."

echo
echo "Verificando GlobalMemoryStatusEx..."

grep -n -A65 -B5 \
"BOOL WINAPI DECLSPEC_HOTPATCH GlobalMemoryStatusEx" \
"$WINE/dlls/kernelbase/memory.c"

echo
echo "Verificando GlobalMemoryStatus..."

grep -n -A25 -B5 \
"VOID WINAPI GlobalMemoryStatus" \
"$WINE/dlls/kernel32/heap.c"

echo
echo "Verificando configuracao de compilacao..."

grep -n "memory.c" "$WINE/dlls/kernelbase/Makefile.in"

echo
echo "[OK] Diagnostico concluido."
echo "Nenhum arquivo original foi modificado."
