# Ubuntu Build

A general-purpose Ubuntu 26.04 LTS image for building, testing, and packaging software in CI. The current images target Linux on amd64.

| Area | Included tools |
| --- | --- |
| C and C++ | GCC and G++ 16.2, Clang and LLVM 23 with sanitizer runtimes, LLD, LLDB, GDB, binutils, NASM, ccache, Clang Format, Clang Tidy, Cppcheck 2.22 |
| Build systems | Make, CMake 4.5.1, Ninja, Meson, pkg-config, Autoconf, Automake, Libtool, gettext, Bison, Flex, gperf |
| Languages | Python with development headers, pip, and venv, Go, and Rust with Cargo, rustfmt, and Clippy |
| CI utilities | Git, Git LFS, curl, wget, SSH client, rsync, GnuPG, jq, ShellCheck, and common archive tools |
| Packaging and native development | dpkg-dev, debhelper, fakeroot, headers for glibc, OpenSSL, zlib, zstd, libffi, libelf and libdw, plus pahole, bc, cpio, and kmod |

`cc`, `gcc`, `c++`, and `g++` use GCC 16.2. The versioned `gcc-16` and `g++-16` names are also available. Set `CC=clang CXX=clang++` to select LLVM when configuring a build.

GCC comes from the [official GCC image](https://hub.docker.com/_/gcc). LLVM comes from the [LLVM 23 release branch](https://apt.llvm.org/), which can publish builds ahead of a patch release. CMake uses the [upstream Linux release](https://github.com/Kitware/CMake/releases/tag/v4.5.1), and Cppcheck is built from its [upstream source release](https://github.com/cppcheck-opensource/cppcheck/releases/tag/2.22.0). The other toolchain packages come from Ubuntu and their installed versions are listed in `/usr/share/ubuntu-build/packages.tsv`. Use a Python virtual environment for project dependencies.

## Use in GitLab CI

The GitLab registry requires access to the `docker-images` project. Other consumers can use `danger89/ubuntu-build:26.04` from Docker Hub as their CI image.

```yaml
build:
  image: registry.melroy.org/melroy/docker-images/ubuntu-build:26.04
  script:
    - cmake -S . -B build -G Ninja
    - cmake --build build
    - ctest --test-dir build --output-on-failure
```

## Use as a base image

```dockerfile
FROM danger89/ubuntu-build:26.04
```

The `26.04` tag follows refreshed builds. Each published build also has a `26.04-YYYYMMDD-<pipeline-iid>` tag. Use the registry digest to keep CI on exactly the same image until you choose to update it.
