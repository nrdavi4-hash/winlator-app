#!/data/data/com.termux/files/usr/bin/bash

cd "$HOME/winlator-app" || exit 1

ROOTFS="app/src/main/assets/rootfs.tzst"

echo "===== EXECUTÁVEL WINE ====="
tar --zstd -xOf "$ROOTFS" ./opt/wine/bin/wine > /dev/null 2>&1

tar --zstd -tf "$ROOTFS" |
grep -E '^./opt/wine/bin/(wine|wineserver)$'

echo
echo "===== INFORMAÇÕES DO WINE ====="
tar --zstd -xOf "$ROOTFS" ./opt/wine/bin/wine 2>/dev/null |
strings |
grep -iE 'wine [0-9]|wine version|10\.10|build|version' |
head -40

echo
echo "===== INFORMAÇÕES DO WINE.INF ====="
tar --zstd -xOf "$ROOTFS" ./opt/wine/share/wine/wine.inf 2>/dev/null |
grep -iE 'version|product|wine' |
head -50

echo
echo "===== EXPORTAÇÕES DO KERNELBASE 64-BIT ====="
objdump -p build/vortekmemory-inspect/opt_wine_lib_wine_x86_64-windows_kernelbase.dll 2>/dev/null |
grep -iE 'GlobalMemoryStatusEx|GetPhysicallyInstalledSystemMemory'

echo
echo "===== EXPORTAÇÕES DO KERNELBASE 32-BIT ====="
objdump -p build/vortekmemory-inspect/opt_wine_lib_wine_i386-windows_kernelbase.dll 2>/dev/null |
grep -iE 'GlobalMemoryStatusEx|GetPhysicallyInstalledSystemMemory'

echo
echo "===== FIM DA ANÁLISE ====="
