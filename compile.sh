#!/bin/sh
# =========================================
# compile.sh - Java files ko compile karna (Linux / Mac)
# Sirf tab chalao jab koi .java file badli ho. Phir Tomcat restart karo.
# =========================================
cd "$(dirname "$0")" || exit 1
javac --release 11 -encoding UTF-8 -d WEB-INF/classes WEB-INF/src/pethome/*.java && echo "Compile done. Ab Tomcat restart karo."
