# Versioning and releases

The `slang-server` binary and editor clients share compatible major and minor
versions. VS Code has an independent patch version; Neovim revisions are the
commits in its mirror repository.

## Version sources

| Component | Version source | Release workflow |
| --- | --- | --- |
| Server | [`VERSION`](https://github.com/hudson-trading/slang-server/blob/main/VERSION) | `release.yml` |
| VS Code extension | [`clients/vscode/package.json`](https://github.com/hudson-trading/slang-server/blob/main/clients/vscode/package.json) | `vscode-publish.yml`, directly or from `release.yml` |
| Neovim plugin | [`CLIENT_VERSION`](https://github.com/hudson-trading/slang-server/blob/main/clients/neovim/lua/slang-server/_lsp/capabilities.lua) | `neovim-sync.yml`, directly or from `release.yml` |

The Neovim plugin is mirrored to
[slang-server.nvim](https://github.com/hudson-trading/slang-server.nvim) rather
than published to a registry. Its rockspec is used for CI only and remains at
`scm-1`.

## Coordinated releases

A major or minor release updates `CLIENT_VERSION` from `VERSION`. After
uploading the server assets, it applies the same bump to VS Code and syncs
Neovim. Server patch releases do not publish either client. Re-running an
existing tag only rebuilds and replaces its server assets.

Dry-run mode calculates the next version, builds the branch selected in the
**Run workflow** dialog, and prepares archives without pushing or publishing
anything. Select a pull request branch to exercise its release build.

## Compatibility

Editor clients require a server with at least their major and minor version.
The server also warns when a client has an older major or minor version. Patch
differences do not generate compatibility warnings.

Each client advertises its name and version through the
`experimental.slangClient` initialization capability. The server uses this
information to detect an older client during initialization. Neovim 0.11 and
newer receive the capability through `vim.lsp.config`; configurations for older
Neovim versions can use `make_client_capabilities()` from
`slang-server._lsp.capabilities`.

## Server release assets

This fork builds and tests Linux and Windows in GitHub Actions. Server releases
provide x64 and arm64 archives for both platforms. macOS CI jobs and release
archives are omitted; the `macos-release` preset remains available for local builds.
The VS Code installer uses the canonical names, such as
`slang-server-linux-x64.tar.gz` and `slang-server-windows-x64.zip`.

Releases also include `slang-server-old-linux-x64-gcc.tar.gz` and
`slang-server-linux-arm64-clang.tar.gz` compatibility aliases for clients that
predate the canonical Linux names. Keep these aliases until those client
versions no longer need to install current server releases.

## Linux x64 with glibc 2.17

The [Linux x64 (glibc 2.17) workflow](https://github.com/Bigyin1/slang-server/actions/workflows/glibc-2.17.yml)
builds on Ubuntu with Clang and a checksum-pinned conda-forge sysroot. The job
checks ELF dependencies, runs the C++ suite on Ubuntu, and verifies startup and
analysis on CentOS 7 with glibc 2.17. Download
`slang-server-linux-x64-glibc-2.17` from the workflow's artifacts and extract the
included tarball to get the binary.

Starting with v0.3.5, server releases also include
`slang-server-linux-x64-glibc-2.17.tar.gz` alongside the canonical Linux x64 archive.

To build locally on Linux x64 with modern Clang, LLD, CMake, Ninja, and
`curl`, `unzip` and `zstd` installed:

```sh
export SLANG_GLIBC217_TOOLCHAIN="$PWD/build/glibc-2.17-toolchain"
bash scripts/install-glibc-2.17-toolchain.sh "$SLANG_GLIBC217_TOOLCHAIN"
CC=clang CXX=clang++ cmake -B build/linux-glibc-2.17 -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE=cmake/LinuxGlibc217.cmake \
  -DCMAKE_BUILD_TYPE=Release -DSLANG_SERVER_STATIC_LINK_STDLIB=ON
cmake --build build/linux-glibc-2.17 --parallel 2
bash scripts/check-glibc-2.17.sh build/linux-glibc-2.17/bin/slang-server
ctest --test-dir build/linux-glibc-2.17 --output-on-failure
```
