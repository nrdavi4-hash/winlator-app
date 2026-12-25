#!/data/data/com.termux/files/usr/bin/bash

cd "$HOME/winlator-app" || exit 1

DIR="build/vortekmemory-inspect"
SOURCE="wine-10.10-src"

echo "===== VERSÃO DO CÓDIGO-FONTE ====="
git -C "$SOURCE" describe --tags --always
git -C "$SOURCE" log -1 --format='%H%n%s'

echo
echo "===== VERSÕES NAS DLLS ====="

for f in "$DIR"/*kernelbase.dll "$DIR"/*ntdll.dll "$DIR"/*ntdll.so; do
    [ -f "$f" ] || continue

    echo
    echo "----- $(basename "$f") -----"

    file "$f"

    if command -v strings >/dev/null 2>&1; then
        strings "$f" 2>/dev/null |
        grep -iE 'wine|10\.10|version|kernelbase|ntdll|build' |
        head -25
    fi

    if command -v llvm-objdump >/dev/null 2>&1; then
        llvm-objdump -p "$f" 2>/dev/null |
        grep -iE 'Time/Date|DLL Name|ImageBase|Subsystem' |
        head -15
    elif command -v objdump >/dev/null 2>&1; then
        objdump -p "$f" 2>/dev/null |
        grep -iE 'Time/Date|DLL Name|ImageBase|Subsystem' |
        head -15
    fi
done

echo
echo "===== PATCH VORTEKMEMORY ====="
grep -n -B8 -A20 'VORTEK_MEMORY_24GB' \
"$SOURCE/dlls/kernelbase/memory.c"

echo
echo "===== STATUS DO CÓDIGO-FONTE ====="
git -C "$SOURCE" status --short

echo
echo "===== FIM ====="
