#!/data/data/com.termux/files/usr/bin/bash
set -eu

ROOT="$HOME/winlator-app"
WINE="$ROOT/wine-10.10-src"

echo "===== VORTEKMEMORY BUILD PREPARATION ====="

if [ ! -f "$WINE/dlls/kernelbase/memory.c" ]; then
    echo "[ERRO] Wine 10.10 não encontrado."
    exit 1
fi

if ! grep -q "VORTEK_MEMORY_24GB" \
    "$WINE/dlls/kernelbase/memory.c"; then
    echo "[ERRO] Patch VortekMemory não encontrado."
    exit 1
fi

echo "[OK] Patch VortekMemory encontrado."

echo
echo "===== HOST ====="
uname -a

echo
echo "===== COMPILADORES ====="
for tool in clang gcc make cmake ninja pkg-config python3 git; do
    command -v "$tool" || echo "$tool NÃO ENCONTRADO"
done

echo
echo "===== ANDROID NDK ====="
find "$HOME" "$PREFIX" -type f -name clang \
    -path '*/toolchains/llvm/prebuilt/*/bin/clang' \
    2>/dev/null | head -20

echo
echo "===== WINE SOURCE ====="
git -C "$WINE" rev-parse --short HEAD

echo
echo "===== PATCH STATUS ====="
git -C "$WINE" status --short

echo
echo "[OK] Diagnóstico concluído."
echo "Nenhuma DLL foi compilada ou instalada."
