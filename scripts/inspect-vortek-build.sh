#!/data/data/com.termux/files/usr/bin/bash
set -eu

cd "$HOME/winlator-app"

echo "===== WINE GlobalMemoryStatusEx ====="
sed -n '1300,1415p' wine-10.10-src/dlls/kernelbase/memory.c

echo
echo "===== WINE BUILD CONFIGURATION ====="
sed -n '1,100p' wine-10.10-src/dlls/kernelbase/Makefile.in

echo
echo "===== WINLATOR WINE IMPORT ====="
sed -n '380,465p' app/src/main/java/com/winlator/SettingsFragment.java

echo
echo "===== ROOTFS WINE DIRECTORY ====="
sed -n '55,100p' app/src/main/java/com/winlator/xenvironment/RootFS.java

echo
echo "===== BUILD SCRIPTS ====="
find . -maxdepth 4 -type f \
  \( -iname '*wine*.sh' -o -iname '*build*.sh' -o -iname '*wine*.yml' \) \
  ! -path './.git/*' \
  ! -path './wine-10.10-src/*' | sort | head -100

echo
echo "===== SUBMODULES ====="
git submodule status

echo
echo "===== INSPECTION COMPLETE ====="
