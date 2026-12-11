FROM gcc:16.2.0-trixie@sha256:05005d4d1cb504925eb8241930b9fb8c8ade4b09d031b14943781391d6086cde AS gcc
FROM ubuntu:26.04 AS toolchain

ARG build_date
LABEL org.opencontainers.image.title="Ubuntu build environment" \
      org.opencontainers.image.description="Ubuntu LTS build image with GCC, LLVM, Python, Go and Rust" \
      org.opencontainers.image.created="${build_date}" \
      org.opencontainers.image.source="https://gitlab.melroy.org/melroy/docker-images"

RUN set -eu; \
    export DEBIAN_FRONTEND=noninteractive; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /etc/apt/keyrings; \
    curl --fail --silent --show-error --location \
        https://apt.llvm.org/llvm-snapshot.gpg.key -o /tmp/llvm.asc; \
    fingerprints="$(gpg --batch --show-keys --with-colons /tmp/llvm.asc | \
        awk -F: '$1 == "pub" { primary = 1; next } $1 == "fpr" && primary { print $10; primary = 0 }')"; \
    test "$fingerprints" = 6084F3CF814B57C1CF12EFD515CF4D18AF4F7421; \
    install -m 0644 /tmp/llvm.asc /etc/apt/keyrings/llvm.asc; \
    printf '%s\n' 'deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/resolute/ llvm-toolchain-resolute-23 main' \
        > /etc/apt/sources.list.d/llvm.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        binutils ccache clang-23 clang-format-23 clang-tidy-23 gdb \
        libclang-rt-23-dev lld-23 lldb-23 llvm-23 nasm \
        autoconf automake bison flex gettext gperf libtool make meson ninja-build pkg-config \
        cargo golang-go python3 python3-dev python3-pip python3-venv rust-clippy rustc rustfmt \
        file git git-lfs jq openssh-client patch rsync shellcheck wget xz-utils zip unzip zstd \
        bc cpio debhelper dpkg-dev fakeroot kmod pahole \
        libc6-dev libdw-dev libelf-dev libffi-dev libgmp10 libisl23 libmpc3 libmpfr6 \
        libssl-dev libzstd-dev zlib1g-dev; \
    rm -rf /var/lib/apt/lists/* /tmp/llvm.asc /root/.gnupg

COPY --from=gcc /usr/local/ /usr/local/
COPY --from=gcc /etc/ld.so.conf.d/000-local-lib.conf /etc/ld.so.conf.d/000-local-lib.conf

RUN set -eu; \
    ldconfig; \
    ln -s gcc /usr/local/bin/gcc-16; \
    ln -s gcc /usr/local/bin/cc; \
    ln -s g++ /usr/local/bin/g++-16; \
    ln -sf /usr/bin/go /usr/local/bin/go; \
    ln -sf /usr/bin/gofmt /usr/local/bin/gofmt; \
    install -d /usr/share/ubuntu-build; \
    dpkg-query -W -f='${binary:Package}\t${Version}\n' > /usr/share/ubuntu-build/packages.tsv

ARG cmake_version=4.5.1
ARG cmake_sha256=83b71181fb62b4fe8f26067a9321448572e7a43bd04ff6c7f54a24c33698f16d
RUN set -eu; \
    curl --fail --silent --show-error --location \
        "https://github.com/Kitware/CMake/releases/download/v${cmake_version}/cmake-${cmake_version}-linux-x86_64.tar.gz" \
        -o /tmp/cmake.tar.gz; \
    printf '%s  %s\n' "$cmake_sha256" /tmp/cmake.tar.gz | sha256sum --check; \
    install -d /opt/cmake; \
    tar -xzf /tmp/cmake.tar.gz -C /opt/cmake --strip-components=1; \
    rm /tmp/cmake.tar.gz

ENV PATH="/opt/cmake/bin:/usr/lib/llvm-23/bin:${PATH}" LANG=C.UTF-8

FROM toolchain AS cppcheck
ARG cppcheck_version=2.22.0
ARG cppcheck_sha256=d74945deb2d50393430e07596b766f8a779512c7f60dac2a30ea64e059ece57b
RUN --mount=type=cache,target=/root/.cache/ccache set -eu; \
    curl --fail --silent --show-error --location \
        "https://codeload.github.com/cppcheck-opensource/cppcheck/tar.gz/refs/tags/${cppcheck_version}" \
        -o /tmp/cppcheck.tar.gz; \
    printf '%s  %s\n' "$cppcheck_sha256" /tmp/cppcheck.tar.gz | sha256sum --check; \
    install -d /tmp/cppcheck-source; \
    tar -xzf /tmp/cppcheck.tar.gz -C /tmp/cppcheck-source --strip-components=1; \
    cmake -S /tmp/cppcheck-source -B /tmp/cppcheck-build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/opt/cppcheck \
        -DCMAKE_CXX_COMPILER_LAUNCHER=ccache -DUSE_MATCHCOMPILER=ON; \
    cmake --build /tmp/cppcheck-build --parallel 4; \
    cmake --install /tmp/cppcheck-build --strip; \
    install -Dm644 /tmp/cppcheck-source/COPYING /opt/cppcheck/share/licenses/cppcheck/COPYING; \
    test "$(/opt/cppcheck/bin/cppcheck --version)" = "Cppcheck $cppcheck_version"

FROM toolchain
COPY --from=cppcheck /opt/cppcheck/ /opt/cppcheck/
ENV PATH="/opt/cppcheck/bin:${PATH}"
