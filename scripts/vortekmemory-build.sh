#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

ROOT="$HOME/winlator-app"
WINE="$ROOT/wine-10.10-src"
OUT="$ROOT/build/vortekmemory"
MEMORY="$WINE/dlls/kernelbase/memory.c"

echo "========================================"
echo "       VORTEKMEMORY BUILD CHECK"
echo "========================================"

if [ ! -d "$ROOT" ]; then
    echo "[ERRO] Projeto Winlator não encontrado."
    exit 1
fi

if [ ! -f "$MEMORY" ]; then
    echo "[ERRO] Wine 10.10 não encontrado."
    exit 1
fi

mkdir -p "$OUT"

echo
echo "[1/5] Verificando patch de memória..."

if ! grep -q "VORTEK_MEMORY_24GB" "$MEMORY"; then
    echo "[ERRO] Patch de 24 GiB não encontrado."
    exit 1
fi

echo "[OK] Patch encontrado."

echo
echo "[2/5] Gerando cópia do patch..."

BACKUP="$(find "$WINE/dlls/kernelbase" \
    -maxdepth 1 -type f \
    -name 'memory.c.vortek-backup-*' | head -n 1 || true)"

if [ -z "$BACKUP" ]; then
    echo "[ERRO] Backup original não encontrado."
    exit 1
fi

diff -u "$BACKUP" "$MEMORY" \
    > "$OUT/vortekmemory.patch" || true

echo "[OK] Patch salvo em:"
echo "$OUT/vortekmemory.patch"

echo
echo "[3/5] Verificando Android SDK..."

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"

if [ -z "$SDK" ] || [ ! -d "$SDK" ]; then
    echo "[BLOQUEADO] Android SDK não configurado."
    echo "ANDROID_HOME e ANDROID_SDK_ROOT não encontrados."
    exit 2
fi

echo "[OK] SDK: $SDK"

echo
echo "[4/5] Verificando Android NDK..."

NDK="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"

if [ -z "$NDK" ] || [ ! -d "$NDK" ]; then
    echo "[BLOQUEADO] Android NDK não configurado."
    echo "Não vou substituir o compilador do Wine por um clang incompatível."
    exit 2
fi

echo "[OK] NDK: $NDK"

echo
echo "[5/5] Verificando integração do Wine..."

if [ ! -f "$ROOT/app/src/main/assets/rootfs.tzst" ]; then
    echo "[BLOQUEADO] RootFS não encontrado no caminho esperado."
    echo "Nenhum arquivo original foi substituído."
    exit 3
fi

echo "[ATENÇÃO] O patch ainda precisa ser compilado"
echo "e integrado às DLLs do RootFS antes do APK final."

echo
echo "Preparação concluída. APK VortekMemory ainda não gerado."
