#!/bin/sh
# build.sh OUTPUT: compile the style of the apps
set -eu
cd "$(dirname "$0")"
made=$(mktemp -d)
/usr/lib/qt6/libexec/moc -I/usr/include/x86_64-linux-gnu/qt6/QtWidgets style.cpp -o "$made/style.moc"
mkdir -p "$1"
g++ -std=c++20 -O2 -Wall -Wextra -fPIC -shared -DQT_NO_DEBUG -I"$made" -I. $(pkg-config --cflags Qt6Widgets) style.cpp \
    -o "$1/dionysos.so" $(pkg-config --libs Qt6Widgets)
