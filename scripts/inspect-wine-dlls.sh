#!/data/data/com.termux/files/usr/bin/bash

set -u
cd "$HOME/winlator-app" || exit 1

ROOTFS="app/src/main/assets/rootfs.tzst"
OUT="build/vortekmemory-inspect"

mkdir -p "$OUT"

echo "===== LOCALIZANDO DLLS NO ROOTFS ====="

tar --zstd -tf "$ROOTFS" 2>/dev/null |
grep -Ei '/(kernelbase|ntdll)\.(dll|so)$' |
sort -u > "$OUT/dll-list.txt"

if [ ! -s "$OUT/dll-list.txt" ]; then
    echo "[ERRO] Nenhuma DLL encontrada."
    exit 1
fi

cat "$OUT/dll-list.txt"

echo
echo "===== EXTRAINDO ARQUIVOS PARA INSPEÇÃO ====="

while IFS= read -r entry; do
    [ -n "$entry" ] || continue

    safe_name=$(echo "$entry" | sed 's#^./##; s#/#_#g')
    output="$OUT/$safe_name"

    if tar --zstd -xOf "$ROOTFS" "$entry" > "$output" 2>/dev/null; then
        echo "[OK] $output"
    else
        rm -f "$output"
        echo "[ERRO] $entry"
    fi
done < "$OUT/dll-list.txt"

echo
echo "===== ARQUITETURA DOS ARQUIVOS ====="

for f in "$OUT"/*; do
    [ -f "$f" ] || continue
    case "$f" in
        *dll|*so)
            file "$f"
            ;;
    esac
done

echo
echo "===== HASH SHA256 ====="
sha256sum "$OUT"/* 2>/dev/null

echo
echo "===== RESUMO ====="
echo "Arquivos encontrados:"
wc -l < "$OUT/dll-list.txt"

echo "Diretório de inspeção: $OUT"
echo "RootFS original: preservado."
