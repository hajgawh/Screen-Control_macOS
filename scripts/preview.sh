#!/bin/bash
set -eu
mkdir -p build docs
swiftc -swift-version 5 -D PREVIEW Sources/*.swift scripts/Preview.swift -o build/preview
SCREEN_LANG=zh build/preview preview
SCREEN_LANG=en build/preview preview
