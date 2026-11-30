# Windows x64 Release portable deployment

## Build and package

The Release executable is built with Qt 5.15.2, MSVC v142 and GStreamer 1.18.1:

```powershell
& 'D:\ROS2Android\QGC_modification\QGC4.4\tools\windows\build-QGC4.4.5-current.cmd'
powershell -NoProfile -ExecutionPolicy Bypass -File 'D:\ROS2Android\QGC_modification\QGC4.4\tools\windows\package-QGC4.4.5-release.ps1'
```

The packaging script refuses an existing destination. Pass `-Destination` with a new D-drive folder for another build. It copies only the executable and staged runtime DLLs, then runs Qt's `windeployqt --release --compiler-runtime --qmldir` for Qt libraries, QML modules and plugins. GStreamer runtime DLLs and its plugin DLLs are included. No SDK headers, development libraries, PDB files or source tree are shipped.

## Copy to another PC

Copy the **entire** `QGC-4.4.5-4G-Release-Win64` folder to a Windows x64 PC. Keep the directory structure intact. Double-click `Start_QGC.bat` from inside the copied folder. The launcher restricts `PATH` to that folder and Windows system directories, sets Qt's plugin and QML search paths, and points GStreamer at the sibling `gstreamer-plugins` directory and bundled plugin scanner. The writable `cache` folder is created on first use for GStreamer's plugin registry. QGC's Windows video initialization also resolves `gstreamer-plugins` relative to `QGroundControl.exe`.

For network telemetry or video, Windows Firewall may ask whether to allow QGroundControl network access. Select the networks appropriate for the deployment environment. Configure the HyperLTE link in QGC on that PC; no device address or credentials are bundled. Do not connect a live aircraft for the initial launch check.

## Folder contents

| Path | Purpose |
| --- | --- |
| `QGroundControl.exe` | Release application |
| `Start_QGC.bat`, `qt.conf` | Portable startup and Qt paths |
| `Qt5*.dll`, `Qt*`, `platforms`, `imageformats`, other Qt module/plugin folders | Qt runtime and QML |
| `gstreamer-1.0-0.dll`, other GStreamer runtime DLLs | GStreamer runtime |
| `gstreamer-plugins\*.dll`, `gst-plugin-scanner.exe` | GStreamer plugin set and scanner |
| `vcruntime140*.dll`, `msvcp140*.dll`, `SDL2.dll` | MSVC and input runtime |
| `COPYING.md` | QGroundControl license |
| `FILE_MANIFEST.csv` | Relative path, size and SHA-256 for shipped files |

Generated `cache` files are not part of the manifest. The manifest covers files present at package creation; if the folder is changed, regenerate it.

## Verification and limits

On the development PC, `windeployqt` succeeded, GStreamer 1.18.1 loaded `rtspsrc` from the portable `gstreamer-plugins` path with an isolated `PATH`, and `Start_QGC.bat` launched the portable executable. Its Qt, GStreamer and VC modules loaded from the portable folder; no module from the Qt, Visual Studio or GStreamer development directories was observed. This checks local startup and dependency paths. A truly clean Windows x64 machine and a HyperLTE video stream have **not** yet been tested. Before field use, verify launch, map, telemetry, video decoding and panel behavior on the intended target PC without development software installed.
