@echo off
REM Compila e roda o app (Windows). Rode a partir da pasta do projeto.
cd /d "%~dp0"
if not exist out mkdir out
javac --release 8 -encoding UTF-8 -d out -cp "lib/*" src\hemocentro\*.java || exit /b 1
java -Dfile.encoding=UTF-8 -cp "out;lib/*" hemocentro.App
