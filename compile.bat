@echo off
REM =========================================
REM compile.bat - Java files ko compile karna (Windows)
REM Sirf tab chalao jab koi .java file badli ho. Phir Tomcat restart karo.
REM =========================================
cd /d "%~dp0"
javac --release 11 -encoding UTF-8 -d WEB-INF\classes WEB-INF\src\pethome\*.java
if errorlevel 1 (
    echo Compile FAILED. Upar error dekho.
) else (
    echo Compile done. Ab Tomcat restart karo.
)
pause
