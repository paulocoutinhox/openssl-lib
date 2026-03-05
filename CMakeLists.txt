cmake_minimum_required(VERSION 3.20)
project(openssl-lib VERSION 3.6.1 LANGUAGES C)

set(OPENSSL_LIB_VERSION ${PROJECT_VERSION})
include(${CMAKE_CURRENT_LIST_DIR}/cmake/openssl-lib.cmake)
