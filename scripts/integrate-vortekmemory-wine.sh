#!/data/data/com.termux/files/usr/bin/bash
set -eu

ROOT="$HOME/winlator-app"
WINE="$ROOT/wine-10.10-src"
FILE="$WINE/dlls/kernelbase/memory.c"

if [ ! -f "$FILE" ]; then
    echo "[ERRO] Wine 10.10 não encontrado."
    exit 1
fi

if grep -q "VORTEK_MEMORY_24GB" "$FILE"; then
    echo "[AVISO] VortekMemory já está integrado."
    exit 0
fi

BACKUP="$FILE.vortek-backup-$(date +%Y%m%d-%H%M%S)"
cp "$FILE" "$BACKUP"

python3 - "$FILE" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
source = path.read_text()

marker = "/* VORTEK_MEMORY_24GB */"

if marker in source:
    raise SystemExit("VortekMemory já existe.")

function = "BOOL WINAPI DECLSPEC_HOTPATCH GlobalMemoryStatusEx( MEMORYSTATUSEX *status )"
start = source.find(function)

if start < 0:
    raise SystemExit("GlobalMemoryStatusEx não encontrada.")

brace = source.find("{", start)
depth = 0
end = -1

for i in range(brace, len(source)):
    if source[i] == "{":
        depth += 1
    elif source[i] == "}":
        depth -= 1
        if depth == 0:
            end = i + 1
            break

if end < 0:
    raise SystemExit("Não foi possível localizar o fim da função.")

patch = r'''

    /* VORTEK_MEMORY_24GB */
    {
        const ULONGLONG vortek_target = 24ULL * 1024ULL * 1024ULL * 1024ULL;

        if (status->ullTotalPhys > 0)
        {
            status->ullTotalPhys = vortek_target;

            if (status->ullAvailPhys > vortek_target)
                status->ullAvailPhys = vortek_target;

            if (status->ullAvailPhys <= vortek_target)
                status->dwMemoryLoad =
                    (ULONG)(((vortek_target - status->ullAvailPhys) * 100ULL)
                    / vortek_target);
        }
    }
'''

source = source[:end-1] + patch + source[end-1:]
path.write_text(source)

print("[OK] Patch aplicado.")
PY

echo
echo "[OK] Backup: $BACKUP"
echo "[OK] Arquivo modificado: $FILE"

echo
echo "===== VERIFICACAO ====="
grep -n -A18 "VORTEK_MEMORY_24GB" "$FILE"

echo
echo "[OK] Integração do código concluída."
echo "[INFO] Ainda é necessário compilar e empacotar o Wine."
