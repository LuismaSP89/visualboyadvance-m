@echo off
rem Trae las novedades de visualboyadvance-m/visualboyadvance-m a este fork.
rem   master  = espejo de upstream (solo avance rapido)
rem   no-dlss = master + el interruptor ENABLE_DLSS_NR y la compilacion propia
rem Al terminar, GitHub Actions compila solo ("Windows x64 (no DLSS)").
setlocal
cd /d "%~dp0"

git remote get-url upstream >nul 2>&1 || git remote add upstream https://github.com/visualboyadvance-m/visualboyadvance-m.git

git diff --quiet || (echo Hay cambios sin guardar en esta carpeta. No sigo. & pause & exit /b 1)

echo === Descargando upstream...
git fetch upstream master --tags || (echo Fallo al descargar upstream. & pause & exit /b 1)

echo === Actualizando master...
git checkout master || (pause & exit /b 1)
git merge --ff-only upstream/master || (echo master ya no es un espejo de upstream. Revisalo a mano. & pause & exit /b 1)
git push origin master --tags || (echo Fallo al subir master. & pause & exit /b 1)

echo === Fusionando en no-dlss...
git checkout no-dlss || (pause & exit /b 1)
git merge --no-edit upstream/master
if errorlevel 1 (
    echo.
    echo HAY CONFLICTOS. Los ficheros propios son solo cmake\Options.cmake y
    echo CMakeLists.txt ^(ver FORK_NOTES.md^). Resuelvelos y haz "git commit" y
    echo "git push origin no-dlss", o deshaz con "git merge --abort".
    pause
    exit /b 1
)
git push origin no-dlss || (echo Fallo al subir no-dlss. & pause & exit /b 1)

echo.
echo Listo. La compilacion aparece en:
echo https://github.com/LuismaSP89/visualboyadvance-m/actions
pause
