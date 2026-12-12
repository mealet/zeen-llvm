#!/bin/sh
set -eu

zora check
zora test

mkdir -p dist

zeen examples/hello.zn dist/hello --pkg llvm=src --link LLVM-22

(cd dist && ./hello)

clang dist/hello.o -o dist/hello-bin

set +e
./dist/hello-bin
status=$?
set -e

test "$status" -eq 42
grep -q "ret i32 42" dist/hello.ll

echo "llvm bindings ok"
