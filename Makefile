.PHONY: build test clean

build:
	./scripts/build.sh

test: build
	luajit tests/run_tests.lua
	lua tests/run_tests.lua

clean:
	rm -rf dist
