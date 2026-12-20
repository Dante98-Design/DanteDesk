#!/usr/bin/env bash
# DanteDesk: aplica nombre e íconos antes de compilar. Se ejecuta desde la raíz del repo.
set -e
B=dantedesk/brand
APP="${DD_APP_NAME:-DanteDesk}"

# Íconos de escritorio (Windows / Linux / macOS)
cp "$B/icon.png" res/icon.png
cp "$B/mac-icon.png" res/mac-icon.png
cp "$B/32x32.png" "$B/64x64.png" "$B/128x128.png" "$B/128x128@2x.png" res/
cp "$B/icon.ico" res/icon.ico
cp "$B/icon.ico" flutter/windows/runner/resources/app_icon.ico
cp "$B/tray-icon.ico" res/tray-icon.ico
cp "$B/icon.svg" res/scalable.svg
cp "$B/icon.svg" flutter/assets/icon.svg

# Íconos de Android
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "$B"/android/mipmap-$d/*.png flutter/android/app/src/main/res/mipmap-$d/
done
perl -pi -e 's/#ffffff/#F97316/i' flutter/android/app/src/main/res/values/ic_launcher_background.xml

# Nombre visible
perl -pi -e "s/android:label=\"RustDesk/android:label=\"$APP/g" flutter/android/app/src/main/AndroidManifest.xml
perl -pi -e "s/^Name=RustDesk\$/Name=$APP/" res/rustdesk.desktop res/rustdesk-link.desktop
perl -pi -e "s/APP_NAME: RwLock<String> = RwLock::new\(\"RustDesk\"/APP_NAME: RwLock<String> = RwLock::new(\"$APP\"/" libs/hbb_common/src/config.rs
grep -q "RwLock::new(\"$APP\"" libs/hbb_common/src/config.rs || { echo "No se pudo aplicar el nombre $APP"; exit 1; }

# Windows: el instalador copia rustdesk.exe pero espera <APP>.exe; renombrarlo también en la instalación nueva
perl -0pi -e 's/(copy_exe = )copy_exe_cmd\(&src_exe, &exe, &path\)\?,(\r?\n\s+import_config)/$1format!("{}\\n{}", copy_exe_cmd(&src_exe, &exe, &path)?, rename_exe_cmd(&src_exe, &path)?),$2/' src/platform/windows.rs
grep -q 'rename_exe_cmd(&src_exe, &path)?),' src/platform/windows.rs || { echo "No se pudo aplicar el arreglo del instalador de Windows"; exit 1; }

echo "Marca $APP aplicada"
