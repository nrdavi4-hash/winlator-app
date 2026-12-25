#!/data/data/com.termux/files/usr/bin/bash

cd "$HOME/winlator-app" || exit 1

ROOTFS="app/src/main/assets/rootfs.tzst"
PATCHES="app/src/main/assets/rootfs_patches.tzst"

echo "===== FERRAMENTAS ====="
command -v tar
command -v zstd

echo
echo "===== TAMANHO DOS PACOTES ====="
ls -lh "$ROOTFS" "$PATCHES"

echo
echo "===== HASH ROOTFS ====="
sha256sum "$ROOTFS" "$PATCHES"

list_archive() {
    local archive="$1"
    local title="$2"

    echo
    echo "===== $title ====="

    if tar --zstd -tf "$archive" 2>/dev/null; then
        return
    fi

    if command -v zstd >/dev/null 2>&1; then
        zstd -dc "$archive" 2>/dev/null | tar -tf -
        return
    fi

    echo "[ERRO] Não foi possível listar o arquivo."
}

list_archive "$ROOTFS" "ARQUIVOS DO ROOTFS" |
grep -Ei '(^|/)(opt/wine|wine/bin|wine/lib)|kernelbase|ntdll|wine64' |
head -150

list_archive "$PATCHES" "ARQUIVOS DOS PATCHES" |
head -150

echo
echo "===== APLICAÇÃO DOS PATCHES ====="
sed -n '1060,1110p' \
app/src/main/java/com/winlator/XServerDisplayActivity.java

echo
echo "===== CONFIGURAÇÃO ROOTFS ====="
sed -n '1,100p' \
app/src/main/java/com/winlator/xenvironment/RootFS.java

echo
echo "===== FIM DO SCAN ====="
