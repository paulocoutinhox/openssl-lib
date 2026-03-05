include_guard(GLOBAL)

if(TARGET OpenSSL::SSL)
    return()
endif()

if(NOT OPENSSL_LIB_VERSION)
    set(OPENSSL_LIB_VERSION "3.6.1" CACHE STRING "OpenSSL version")
endif()

set(OPENSSL_LIB_REPO "paulocoutinhox/openssl-lib" CACHE STRING "GitHub repository")
option(OPENSSL_LIB_USE_PREBUILT "Download prebuilt OpenSSL" ON)

# platform detection
if(CMAKE_SYSTEM_NAME STREQUAL "iOS")
    set(_oa_platform "ios")
elseif(CMAKE_SYSTEM_NAME STREQUAL "tvOS")
    set(_oa_platform "tvos")
elseif(CMAKE_SYSTEM_NAME STREQUAL "watchOS")
    set(_oa_platform "watchos")
elseif(ANDROID)
    set(_oa_platform "android")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    set(_oa_platform "macos")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(_oa_platform "linux")
elseif(WIN32)
    set(_oa_platform "windows")
endif()

# archive name based on platform and architecture
if(_oa_platform STREQUAL "linux")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64|ARM64")
        set(_oa_archive "openssl-linux-aarch64.zip")
    else()
        set(_oa_archive "openssl-linux-x86_64.zip")
    endif()
elseif(_oa_platform STREQUAL "windows")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64|arm64")
        set(_oa_archive "openssl-windows-arm64.zip")
    elseif(CMAKE_SIZEOF_VOID_P EQUAL 4)
        set(_oa_archive "openssl-windows-x86.zip")
    else()
        set(_oa_archive "openssl-windows-x64.zip")
    endif()
elseif(_oa_platform)
    set(_oa_archive "openssl-${_oa_platform}.zip")
endif()

# download prebuilt binaries
set(_oa_prefix "${CMAKE_BINARY_DIR}/_openssl_lib")

if(OPENSSL_LIB_USE_PREBUILT AND _oa_archive AND NOT EXISTS "${_oa_prefix}/include")
    set(_oa_url "https://github.com/${OPENSSL_LIB_REPO}/releases/download/v${OPENSSL_LIB_VERSION}/${_oa_archive}")
    set(_oa_dl "${CMAKE_BINARY_DIR}/${_oa_archive}")

    message(STATUS "openssl-lib: downloading ${_oa_archive}...")
    file(DOWNLOAD "${_oa_url}" "${_oa_dl}" STATUS _oa_dl_status TLS_VERIFY ON)
    list(GET _oa_dl_status 0 _oa_dl_code)

    if(_oa_dl_code EQUAL 0)
        file(ARCHIVE_EXTRACT INPUT "${_oa_dl}" DESTINATION "${_oa_prefix}")
        file(REMOVE "${_oa_dl}")
        message(STATUS "openssl-lib: prebuilt ready")
    else()
        list(GET _oa_dl_status 1 _oa_dl_msg)
        message(WARNING "openssl-lib: download failed (${_oa_dl_msg}), falling back to system OpenSSL")
        set(OPENSSL_LIB_USE_PREBUILT OFF)
    endif()
endif()

if(OPENSSL_LIB_USE_PREBUILT AND EXISTS "${_oa_prefix}/include")
    set(_oa_inc "${_oa_prefix}/include")

    # resolve library directory per platform
    if(_oa_platform STREQUAL "ios")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_oa_sdk "iphonesimulator")
        else()
            set(_oa_sdk "iphoneos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _oa_arch)
        else()
            set(_oa_arch "arm64")
        endif()
        set(_oa_lib "${_oa_prefix}/lib/${_oa_sdk}/${_oa_arch}")
        set(_oa_ext ".a")
        set(_oa_type STATIC)

    elseif(_oa_platform STREQUAL "tvos")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_oa_sdk "appletvsimulator")
        else()
            set(_oa_sdk "appletvos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _oa_arch)
        else()
            set(_oa_arch "arm64")
        endif()
        set(_oa_lib "${_oa_prefix}/lib/${_oa_sdk}/${_oa_arch}")
        set(_oa_ext ".a")
        set(_oa_type STATIC)

    elseif(_oa_platform STREQUAL "watchos")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_oa_sdk "watchsimulator")
        else()
            set(_oa_sdk "watchos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _oa_arch)
        else()
            set(_oa_arch "arm64_32")
        endif()
        set(_oa_lib "${_oa_prefix}/lib/${_oa_sdk}/${_oa_arch}")
        set(_oa_ext ".a")
        set(_oa_type STATIC)

    elseif(_oa_platform STREQUAL "android")
        set(_oa_lib "${_oa_prefix}/lib/${ANDROID_ABI}")
        set(_oa_ext ".so")
        set(_oa_type SHARED)

    elseif(_oa_platform STREQUAL "macos")
        set(_oa_lib "${_oa_prefix}/lib")
        set(_oa_ext ".a")
        set(_oa_type STATIC)

    elseif(_oa_platform STREQUAL "linux")
        set(_oa_lib "${_oa_prefix}/lib")
        set(_oa_ext ".a")
        set(_oa_type STATIC)

    elseif(_oa_platform STREQUAL "windows")
        set(_oa_lib "${_oa_prefix}/lib")
        set(_oa_ext ".lib")
        set(_oa_type STATIC)
    endif()

    add_library(OpenSSL::Crypto ${_oa_type} IMPORTED GLOBAL)
    set_target_properties(OpenSSL::Crypto PROPERTIES
        IMPORTED_LOCATION "${_oa_lib}/libcrypto${_oa_ext}"
        INTERFACE_INCLUDE_DIRECTORIES "${_oa_inc}"
    )

    add_library(OpenSSL::SSL ${_oa_type} IMPORTED GLOBAL)
    set_target_properties(OpenSSL::SSL PROPERTIES
        IMPORTED_LOCATION "${_oa_lib}/libssl${_oa_ext}"
        INTERFACE_INCLUDE_DIRECTORIES "${_oa_inc}"
        INTERFACE_LINK_LIBRARIES OpenSSL::Crypto
    )

    set(OPENSSL_FOUND TRUE CACHE BOOL "OpenSSL found via openssl-lib prebuilt")
    set(OPENSSL_INCLUDE_DIR "${_oa_inc}" CACHE PATH "OpenSSL include directory")
    set(OPENSSL_CRYPTO_LIBRARY "${_oa_lib}/libcrypto${_oa_ext}" CACHE FILEPATH "OpenSSL crypto library")
    set(OPENSSL_SSL_LIBRARY "${_oa_lib}/libssl${_oa_ext}" CACHE FILEPATH "OpenSSL SSL library")

    message(STATUS "openssl-lib: using prebuilt for ${_oa_platform}")
else()
    find_package(OpenSSL REQUIRED)
    message(STATUS "openssl-lib: using system OpenSSL")
endif()
