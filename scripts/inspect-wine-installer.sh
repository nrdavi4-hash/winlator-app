#!/data/data/com.termux/files/usr/bin/bash

set -eu

ROOT="$HOME/winlator-app"
cd "$ROOT"

echo "===== WINE INFO ====="
sed -n '1,150p' app/src/main/java/com/winlator/core/WineInfo.java

echo
echo "===== WINE INSTALLER ====="
sed -n '1,260p' app/src/main/java/com/winlator/core/WineInstaller.java

echo
echo "===== WINE INSTALLER REFERENCES ====="
grep -RniE \
"installedWineDir|WineInstaller|container-pattern|download.*wine|wine.*download" \
app/src/main/java/com/winlator --include="*.java" | head -100

echo
echo "===== GRADLE CONFIGURATION ====="
sed -n '1,130p' app/build.gradle

echo
echo "===== MAIN WORKFLOW ====="
sed -n '1,220p' .github/workflows/main.yml

echo
echo "===== INSPECTION COMPLETE ====="
