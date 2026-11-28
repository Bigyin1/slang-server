# ~~~
# SPDX-FileCopyrightText: Hudson River Trading
# SPDX-License-Identifier: MIT
# ~~~

set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR x86_64)
set(triple x86_64-conda-linux-gnu)
set(prefix "$ENV{SLANG_GLIBC217_TOOLCHAIN}")
set(CMAKE_SYSROOT "${prefix}/${triple}/sysroot")
set(gcc_dir "${prefix}/lib/gcc/${triple}/14.3.0")

if(NOT EXISTS "${CMAKE_SYSROOT}/lib64/ld-2.17.so"
   OR NOT EXISTS "${gcc_dir}/libgcc.a"
   OR NOT EXISTS "${gcc_dir}/libstdc++.a")
  message(FATAL_ERROR "Set SLANG_GLIBC217_TOOLCHAIN to the installed toolchain")
endif()

set(CMAKE_C_COMPILER_TARGET ${triple})
set(CMAKE_CXX_COMPILER_TARGET ${triple})
set(CMAKE_C_FLAGS_INIT "--gcc-install-dir=\"${gcc_dir}\"")
set(CMAKE_CXX_FLAGS_INIT "--gcc-install-dir=\"${gcc_dir}\"")
set(CMAKE_EXE_LINKER_FLAGS_INIT "-fuse-ld=lld")

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
