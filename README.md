# OpenSSL Lib

Prebuilt OpenSSL static and shared libraries for cross-platform development. Built via Conan and distributed as individual platform archives through GitHub Releases.

## Supported Platforms

| Platform | Architectures | Output |
|----------|--------------|--------|
| iOS | arm64 (device), arm64 + x86_64 (simulator) | `.a` + `.xcframework` |
| tvOS | arm64 (device), arm64 + x86_64 (simulator) | `.a` + `.xcframework` |
| watchOS | arm64_32 (device), arm64 + x86_64 (simulator) | `.a` + `.xcframework` |
| Android | arm64-v8a, armeabi-v7a, x86_64, x86 | `.so` |
| macOS | arm64 + x86_64 (universal) | `.a` |
| Linux | x86_64, aarch64 | `.a` |
| Windows | x64, x86, arm64 | `.lib` |

## Usage with CMake

### CPM.cmake

```cmake
CPMAddPackage(
    NAME openssl-lib
    GITHUB_REPOSITORY paulocoutinhox/openssl-lib
    GIT_TAG v3.6.1
)

target_link_libraries(your_target PRIVATE OpenSSL::SSL OpenSSL::Crypto)
```

### FetchContent

```cmake
include(FetchContent)

FetchContent_Declare(
    openssl-lib
    GIT_REPOSITORY https://github.com/paulocoutinhox/openssl-lib.git
    GIT_TAG v3.6.1
)

FetchContent_MakeAvailable(openssl-lib)

target_link_libraries(your_target PRIVATE OpenSSL::SSL OpenSSL::Crypto)
```

### Standalone Include

Download `cmake/openssl-lib.cmake` and include it directly:

```cmake
set(OPENSSL_LIB_VERSION "3.6.1")
include(path/to/openssl-lib.cmake)

target_link_libraries(your_target PRIVATE OpenSSL::SSL OpenSSL::Crypto)
```

### How It Works

The `cmake/openssl-lib.cmake` module uses native CMake (`file(DOWNLOAD)` and `file(ARCHIVE_EXTRACT)`) to:

1. Detect the target platform and architecture
2. Download the matching prebuilt archive from GitHub Releases
3. Create `OpenSSL::SSL` and `OpenSSL::Crypto` imported targets
4. Set standard `OPENSSL_INCLUDE_DIR`, `OPENSSL_SSL_LIBRARY`, and `OPENSSL_CRYPTO_LIBRARY` variables

If the download fails, it falls back to system OpenSSL via `find_package(OpenSSL)`.

### Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `OPENSSL_LIB_VERSION` | `3.6.1` | OpenSSL version to download |
| `OPENSSL_LIB_REPO` | `paulocoutinhox/openssl-lib` | GitHub repository for download URLs |
| `OPENSSL_LIB_USE_PREBUILT` | `ON` | Set to `OFF` to use system OpenSSL |

### Archive Resolution

| Target | Archive |
|--------|---------|
| iOS | `openssl-ios.zip` |
| tvOS | `openssl-tvos.zip` |
| watchOS | `openssl-watchos.zip` |
| Android | `openssl-android.zip` |
| macOS | `openssl-macos.zip` |
| Linux x86_64 | `openssl-linux-x86_64.zip` |
| Linux aarch64 | `openssl-linux-aarch64.zip` |
| Windows x64 | `openssl-windows-x64.zip` |
| Windows x86 | `openssl-windows-x86.zip` |
| Windows arm64 | `openssl-windows-arm64.zip` |

## Building From Source

### Prerequisites

- Python 3
- [Conan 2](https://conan.io/) (`pip install conan`)
- Platform-specific toolchains (Xcode for Apple, Android NDK via Conan, MSVC for Windows)

Setup Conan default profile:

```bash
conan profile detect --force
```

### Build Commands

Build all platforms:

```bash
make all
```

Build individual platforms:

```bash
make ios
make tvos
make watchos
make android
make macos
make linux
make windows
```

Build output is placed in the `output/` directory.

### Output Structure

**iOS / tvOS / watchOS:**

```
output/<platform>/
├── include/openssl/
└── lib/
    ├── <sdk>/<arch>/libcrypto.a
    ├── <sdk>/<arch>/libssl.a
    ├── libcrypto.xcframework/
    └── libssl.xcframework/
```

**Android:**

```
output/android/
├── include/openssl/
└── lib/
    ├── arm64-v8a/libcrypto.so, libssl.so
    ├── armeabi-v7a/libcrypto.so, libssl.so
    ├── x86_64/libcrypto.so, libssl.so
    └── x86/libcrypto.so, libssl.so
```

**macOS (universal binary):**

```
output/macos/
├── include/openssl/
└── lib/
    ├── libcrypto.a
    └── libssl.a
```

**Linux / Windows:**

```
output/<platform>-<arch>/
├── include/openssl/
└── lib/
    ├── libcrypto.a (.lib on Windows)
    └── libssl.a (.lib on Windows)
```

## GitHub Actions

Each platform has its own build workflow that can be triggered manually via `workflow_dispatch`:

- `build-ios.yml`
- `build-tvos.yml`
- `build-watchos.yml`
- `build-android.yml`
- `build-macos.yml`
- `build-linux.yml`
- `build-windows.yml`

All platform builds run in parallel.

### Release

When a tag matching `vX.Y.Z` is pushed, the `release.yml` workflow automatically:

1. Triggers all platform builds in parallel
2. Packages each platform output into an individual `.zip` archive
3. Creates a GitHub Release and uploads all archives as assets

```bash
git tag v3.6.1
git push origin v3.6.1
```

## License

MIT License. See [LICENSE](LICENSE) for details.
