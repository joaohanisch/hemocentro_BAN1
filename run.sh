#!/bin/sh
# Compila e roda o app (macOS/Linux). Rode a partir da pasta do projeto.
set -e
cd "$(dirname "$0")"
mkdir -p out
${JAVA_HOME:+$JAVA_HOME/bin/}javac --release 8 -encoding UTF-8 -d out -cp "lib/*" src/hemocentro/*.java
${JAVA_HOME:+$JAVA_HOME/bin/}java -Dfile.encoding=UTF-8 -cp "out:lib/*" hemocentro.App
