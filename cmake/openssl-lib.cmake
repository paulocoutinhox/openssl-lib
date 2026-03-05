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
    set(_osl_platform "ios")
elseif(CMAKE_SYSTEM_NAME STREQUAL "tvOS")
    set(_osl_platform "tvos")
elseif(CMAKE_SYSTEM_NAME STREQUAL "watchOS")
    set(_osl_platform "watchos")
elseif(ANDROID)
    set(_osl_platform "android")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    set(_osl_platform "macos")
elseif(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    set(_osl_platform "linux")
elseif(WIN32)
    set(_osl_platform "windows")
endif()

# archive name based on platform and architecture
if(_osl_platform STREQUAL "linux")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|arm64|ARM64")
        set(_osl_archive "openssl-linux-aarch64.zip")
    else()
        set(_osl_archive "openssl-linux-x86_64.zip")
    endif()
elseif(_osl_platform STREQUAL "windows")
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|aarch64|arm64")
        set(_osl_archive "openssl-windows-arm64.zip")
    elseif(CMAKE_SIZEOF_VOID_P EQUAL 4)
        set(_osl_archive "openssl-windows-x86.zip")
    else()
        set(_osl_archive "openssl-windows-x64.zip")
    endif()
elseif(_osl_platform)
    set(_osl_archive "openssl-${_osl_platform}.zip")
endif()

# download prebuilt binaries
set(_osl_prefix "${CMAKE_BINARY_DIR}/_openssl_lib")

if(OPENSSL_LIB_USE_PREBUILT AND _osl_archive AND NOT EXISTS "${_osl_prefix}/include")
    set(_osl_url "https://github.com/${OPENSSL_LIB_REPO}/releases/download/v${OPENSSL_LIB_VERSION}/${_osl_archive}")
    set(_osl_dl "${CMAKE_BINARY_DIR}/${_osl_archive}")

    message(STATUS "openssl-lib: downloading ${_osl_archive}...")
    file(DOWNLOAD "${_osl_url}" "${_osl_dl}" STATUS _osl_dl_status TLS_VERIFY ON)
    list(GET _osl_dl_status 0 _osl_dl_code)

    if(_osl_dl_code EQUAL 0)
        file(ARCHIVE_EXTRACT INPUT "${_osl_dl}" DESTINATION "${_osl_prefix}")
        file(REMOVE "${_osl_dl}")
        message(STATUS "openssl-lib: prebuilt ready")
    else()
        list(GET _osl_dl_status 1 _osl_dl_msg)
        message(WARNING "openssl-lib: download failed (${_osl_dl_msg}), falling back to system OpenSSL")
        set(OPENSSL_LIB_USE_PREBUILT OFF)
    endif()
endif()

if(OPENSSL_LIB_USE_PREBUILT AND EXISTS "${_osl_prefix}/include")
    set(_osl_inc "${_osl_prefix}/include")

    # resolve library directory per platform
    if(_osl_platform STREQUAL "ios")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_osl_sdk "iphonesimulator")
        else()
            set(_osl_sdk "iphoneos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _osl_arch)
        else()
            set(_osl_arch "arm64")
        endif()
        set(_osl_lib "${_osl_prefix}/lib/${_osl_sdk}/${_osl_arch}")
        set(_osl_ext ".a")
        set(_osl_type STATIC)

    elseif(_osl_platform STREQUAL "tvos")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_osl_sdk "appletvsimulator")
        else()
            set(_osl_sdk "appletvos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _osl_arch)
        else()
            set(_osl_arch "arm64")
        endif()
        set(_osl_lib "${_osl_prefix}/lib/${_osl_sdk}/${_osl_arch}")
        set(_osl_ext ".a")
        set(_osl_type STATIC)

    elseif(_osl_platform STREQUAL "watchos")
        if(CMAKE_OSX_SYSROOT MATCHES "[Ss]imulator")
            set(_osl_sdk "watchsimulator")
        else()
            set(_osl_sdk "watchos")
        endif()
        if(CMAKE_OSX_ARCHITECTURES)
            list(GET CMAKE_OSX_ARCHITECTURES 0 _osl_arch)
        else()
            set(_osl_arch "arm64_32")
        endif()
        set(_osl_lib "${_osl_prefix}/lib/${_osl_sdk}/${_osl_arch}")
        set(_osl_ext ".a")
        set(_osl_type STATIC)

    elseif(_osl_platform STREQUAL "android")
        set(_osl_lib "${_osl_prefix}/lib/${ANDROID_ABI}")
        set(_osl_ext ".so")
        set(_osl_type SHARED)

    elseif(_osl_platform STREQUAL "macos")
        set(_osl_lib "${_osl_prefix}/lib")
        set(_osl_ext ".a")
        set(_osl_type STATIC)

    elseif(_osl_platform STREQUAL "linux")
        set(_osl_lib "${_osl_prefix}/lib")
        set(_osl_ext ".a")
        set(_osl_type STATIC)

    elseif(_osl_platform STREQUAL "windows")
        set(_osl_lib "${_osl_prefix}/lib")
        set(_osl_ext ".lib")
        set(_osl_type STATIC)
    endif()

    add_library(OpenSSL::Crypto ${_osl_type} IMPORTED GLOBAL)
    set_target_properties(OpenSSL::Crypto PROPERTIES
        IMPORTED_LOCATION "${_osl_lib}/libcrypto${_osl_ext}"
        INTERFACE_INCLUDE_DIRECTORIES "${_osl_inc}"
    )

    add_library(OpenSSL::SSL ${_osl_type} IMPORTED GLOBAL)
    set_target_properties(OpenSSL::SSL PROPERTIES
        IMPORTED_LOCATION "${_osl_lib}/libssl${_osl_ext}"
        INTERFACE_INCLUDE_DIRECTORIES "${_osl_inc}"
        INTERFACE_LINK_LIBRARIES OpenSSL::Crypto
    )

    set(OPENSSL_FOUND TRUE CACHE BOOL "OpenSSL found via openssl-lib prebuilt")
    set(OPENSSL_INCLUDE_DIR "${_osl_inc}" CACHE PATH "OpenSSL include directory")
    set(OPENSSL_CRYPTO_LIBRARY "${_osl_lib}/libcrypto${_osl_ext}" CACHE FILEPATH "OpenSSL crypto library")
    set(OPENSSL_SSL_LIBRARY "${_osl_lib}/libssl${_osl_ext}" CACHE FILEPATH "OpenSSL SSL library")

    message(STATUS "openssl-lib: using prebuilt for ${_osl_platform}")
else()
    find_package(OpenSSL REQUIRED)
    message(STATUS "openssl-lib: using system OpenSSL")
endif()
