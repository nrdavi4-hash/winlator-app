#!/data/data/com.termux/files/usr/bin/bash

set -u

ROOT="$HOME/winlator-app"

echo "========== VORTEKMEMORY BUILD INSPECTOR =========="

cd "$ROOT"

echo
echo "===== 1. BUILD FILES ====="

find . -maxdepth 4 -type f \( \
-name "build.gradle" -o \
-name "build.gradle.kts" -o \
-name "CMakeLists.txt" -o \
-name "Makefile" -o \
-name "*.yml" -o \
-name "*.yaml" \
\) | head -100

echo
echo "===== 2. WINE RUNTIME REFERENCES ====="

grep -RniE \
"WineInfo|wineVersion|wine-10|wine.*tar|wine.*bin|wineserver" \
app/src/main app/build.gradle* 2>/dev/null | head -100

echo
echo "===== 3. RUNTIME DIRECTORIES ====="

find app/src/main -maxdepth 5 -type d | grep -Ei \
"wine|runtime|container|rootfs" | head -100

echo
echo "===== 4. NDK AND BUILD CONFIGURATION ====="

grep -RniE \
"externalNativeBuild|ndkVersion|abiFilters|cmake" \
app/build.gradle* build.gradle* gradle.properties 2>/dev/null | head -100

echo
echo "========== INSPECTION COMPLETE =========="
