@echo off
setlocal
set "APP_DIR=%~dp0"
if not exist "%APP_DIR%QGroundControl.exe" (
    echo QGroundControl.exe was not found in "%APP_DIR%".
    exit /b 1
)
if not exist "%APP_DIR%gstreamer-plugins\gstcoreelements.dll" (
    echo GStreamer plugins were not found in "%APP_DIR%gstreamer-plugins".
    exit /b 1
)
set "PATH=%APP_DIR%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem"
set "QT_PLUGIN_PATH=%APP_DIR%"
set "QML2_IMPORT_PATH=%APP_DIR%"
set "GST_PLUGIN_PATH=%APP_DIR%gstreamer-plugins"
set "GST_PLUGIN_PATH_1_0=%APP_DIR%gstreamer-plugins"
set "GST_PLUGIN_SYSTEM_PATH_1_0=%APP_DIR%gstreamer-plugins"
set "GST_PLUGIN_SCANNER=%APP_DIR%gst-plugin-scanner.exe"
set "GST_PLUGIN_SCANNER_1_0=%APP_DIR%gst-plugin-scanner.exe"
if not exist "%APP_DIR%cache" mkdir "%APP_DIR%cache"
set "GST_REGISTRY_1_0=%APP_DIR%cache\gstreamer-registry.bin"
cd /d "%APP_DIR%"
"%APP_DIR%QGroundControl.exe" %*
exit /b %errorlevel%
