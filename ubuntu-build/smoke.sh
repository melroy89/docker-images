#!/usr/bin/env bash
set -euo pipefail

work_dir=$(mktemp -d)
trap 'find "$work_dir" -depth -delete' EXIT
cd "$work_dir"

for compiler in gcc gcc-16 cc g++ g++-16 c++; do
    [[ $("$compiler" -dumpfullversion) == 16.2.0 ]]
done
for tool in clang clang-format clang-tidy ld.lld lldb llvm-as; do
    version=$("$tool" --version)
    printf '%s\n' "$version" | sed -n '1p'
    grep -Eq '(^|[^0-9])23\.[0-9]' <<< "$version"
done

printf '#include <stdio.h>\nint main(void) { return puts("C smoke") < 0; }\n' > hello.c
cc hello.c -o hello-c
[[ $(./hello-c) == "C smoke" ]]
clang -fsanitize=address hello.c -o hello-asan
[[ $(ASAN_OPTIONS=detect_leaks=0 ./hello-asan) == "C smoke" ]]
[[ $(cppcheck --version) == "Cppcheck 2.22.0" ]]
cppcheck --version
cppcheck --quiet --error-exitcode=1 --enable=warning,performance,portability hello.c

cat > hello.cpp <<'EOF'
#include <iostream>
int main() { std::cout << "C++ smoke\n"; }
EOF
c++ hello.cpp -o hello-cxx
[[ $(./hello-cxx) == "C++ smoke" ]]

cat > CMakeLists.txt <<'EOF'
cmake_minimum_required(VERSION 3.20)
project(ubuntu_build_smoke LANGUAGES CXX)
add_executable(hello-llvm hello.cpp)
target_link_options(hello-llvm PRIVATE -fuse-ld=lld)
enable_testing()
add_test(NAME hello-llvm COMMAND hello-llvm)
set_tests_properties(hello-llvm PROPERTIES PASS_REGULAR_EXPRESSION "C\\+\\+ smoke")
EOF
[[ $(cmake --version | sed -n '1p') == "cmake version 4.5.1" ]]
cmake -S . -B build -G Ninja -DCMAKE_CXX_COMPILER=clang++
cmake --build build
ctest --test-dir build --output-on-failure

python3 -m venv venv
venv/bin/python -m pip --version
cat > native_smoke.c <<'EOF'
#include <Python.h>
static struct PyModuleDef module = {
    PyModuleDef_HEAD_INIT, "native_smoke", NULL, -1, NULL
};
PyMODINIT_FUNC PyInit_native_smoke(void) { return PyModule_Create(&module); }
EOF
read -r -a python_includes <<< "$(python3-config --includes)"
cc -shared -fPIC "${python_includes[@]}" native_smoke.c \
    -o "native_smoke$(python3-config --extension-suffix)"
venv/bin/python -c 'import native_smoke'

printf 'package main\nimport "fmt"\nfunc main() { fmt.Println("Go smoke") }\n' > hello.go
[[ $(readlink -f "$(command -v go)") == "$(readlink -f /usr/bin/go)" ]]
[[ $(readlink -f "$(command -v gofmt)") == "$(readlink -f /usr/bin/gofmt)" ]]
go version
gofmt -w hello.go
GOTOOLCHAIN=local go build -o hello-go hello.go
[[ $(./hello-go) == "Go smoke" ]]

rustc --version
cargo --version
rustfmt --version
cargo clippy --version
cargo new --quiet --bin --vcs none --edition 2024 hello-rust
cargo build --offline --manifest-path hello-rust/Cargo.toml
[[ $(hello-rust/target/debug/hello-rust) == "Hello, world!" ]]

mkdir -p package/DEBIAN package/usr/bin
install hello-c package/usr/bin/ubuntu-build-smoke
cat > package/DEBIAN/control <<'EOF'
Package: ubuntu-build-smoke
Version: 1.0
Architecture: amd64
Maintainer: Docker Images <melroy@melroy.org>
Description: Ubuntu build image smoke test
EOF
dpkg-deb --root-owner-group --build package smoke.deb
[[ $(dpkg-deb --field smoke.deb Package) == ubuntu-build-smoke ]]
dpkg-deb --extract smoke.deb unpacked
[[ $(unpacked/usr/bin/ubuntu-build-smoke) == "C smoke" ]]

pkg-config --exists openssl libelf libdw libzstd
pahole --version
