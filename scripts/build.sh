#!/usr/bin/env bash
set -euo pipefail

mkdir -p dist
(cd src && moonc -t ../dist .)
lua scripts/bundle.lua
