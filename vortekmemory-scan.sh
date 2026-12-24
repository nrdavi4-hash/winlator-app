#!/data/data/com.termux/files/usr/bin/bash

ROOT="$HOME/winlator-app"
OUT="$ROOT/VortekMemory-Scan.txt"

echo "======================================"
echo "       VORTEKMEMORY SCANNER 1.0"
echo "======================================"

if [ ! -d "$ROOT/app/src/main" ]; then
    echo "ERRO: projeto Winlator não encontrado."
    exit 1
fi

cd "$ROOT" || exit 1

{
    echo "VORTEKMEMORY SCANNER"
    echo "Data: $(date)"
    echo

    echo "===== 1. ARQUIVOS RELACIONADOS A MEMORIA ====="

    find app/src/main -type f \
    \( -name "*.c" -o -name "*.cpp" -o -name "*.h" \
    -o -name "*.java" -o -name "*.kt" \) \
    | grep -Ei 'memory|mem|dma|vulkan|renderer|wine'

    echo
    echo "===== 2. FUNCOES DE MEMORIA WINDOWS ====="

    grep -RniE \
    'GlobalMemoryStatusEx|GlobalMemoryStatus|ullTotalPhys|ullAvailPhys|dwTotalPhys|dwAvailPhys' \
    app/src/main --include="*.c" --include="*.cpp" \
    --include="*.h" --exclude-dir=build

    echo
    echo "===== 3. CONSULTAS DE MEMORIA LINUX ====="

    grep -RniE \
    'MemTotal|MemAvailable|MemFree|sysinfo|sysconf|/proc/meminfo' \
    app/src/main --include="*.c" --include="*.cpp" \
    --include="*.h" --exclude-dir=build

    echo
    echo "===== 4. ALOCACAO DE MEMORIA ====="

    grep -RniE \
    'malloc|calloc|realloc|mmap|ashmem|ION_IOC|VK_MEMORY_HEAP' \
    app/src/main/cpp --include="*.c" \
    --include="*.cpp" --include="*.h" --exclude-dir=build

    echo
    echo "===== 5. CONFIGURACAO WINE ====="

    grep -RniE \
    'WINEPREFIX|wine64|wineserver|wineboot|kernel32|kernelbase|ntdll' \
    app/src/main --include="*.java" \
    --include="*.cpp" --include="*.h" --exclude-dir=build

    echo
    echo "===== 6. INFORMACOES DO ANDROID ====="

    grep -E 'MemTotal|MemAvailable|MemFree' /proc/meminfo

    echo
    echo "===== FIM DO SCANNER ====="

} > "$OUT" 2>&1

echo
echo "Analise concluida!"
echo "Relatorio: $OUT"
echo
echo "Para visualizar:"
echo "cat $OUT"
