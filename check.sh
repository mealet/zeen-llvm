#!/bin/sh
set -eu

zora check
zora test

mkdir -p dist

zeen examples/hello_world.zn dist/hello --pkg llvm=src --link LLVM-22

(cd dist && ./hello)

clang dist/hello.o -o dist/hello-bin

output=$(./dist/hello-bin)

test "$output" = "Hello, World!"

echo "llvm bindings ok"
