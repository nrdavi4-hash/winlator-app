#!/data/data/com.termux/files/usr/bin/bash

cd "$HOME/winlator-app" || exit 1

echo "======================================"
echo "   VORTEKMEMORY - ROOTFS DIAGNOSTIC"
echo "======================================"

echo
echo "===== ROOTFS INSTALLER ====="
sed -n '1,180p' \
app/src/main/java/com/winlator/xenvironment/RootFSInstaller.java

echo
echo "===== ROOTFS ASSETS ====="
find app/src/main/assets -maxdepth 4 -type f 2>/dev/null \
| grep -Ei 'rootfs|wine|\.tzst|\.tar|\.xz|\.zip' \
| head -100

echo
echo "===== REFERENCIAS AO ROOTFS ====="
grep -RniE 'RootFSInstaller|rootfs.*(tar|tzst|zip)|extract.*rootfs' \
app/src/main/java --include="*.java" 2>/dev/null \
| head -100

echo
echo "===== WINE PATH ====="
grep -RniE 'winePath|/opt/wine|x86_64-windows|i386-windows' \
app/src/main/java --include="*.java" 2>/dev/null \
| head -100

echo
echo "===== GIT STATUS ====="
git status --short

echo
echo "===== DIAGNOSTICO CONCLUIDO ====="
