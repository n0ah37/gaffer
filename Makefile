CFLAGS = -fobjc-arc -Wall -Wextra -Os -framework Foundation

all: bin/gaffer.dylib

bin/gaffer.dylib: $(wildcard src/*.m) $(wildcard src/*.h)
	@mkdir -p bin
	clang $(CFLAGS) -arch arm64e -arch arm64 -dynamiclib $(filter %.m,$^) -o $@
	codesign --force --sign - $@

bin/%_test: tests/%_test.m src/expand.h
	@mkdir -p bin
	clang $(CFLAGS) $< -o $@

test: all bin/expand_test bin/engine_test
	bin/expand_test
	tests/engine.sh

.PHONY: all test
