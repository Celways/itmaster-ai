cmake_minimum_required(VERSION 3.20)
project(iTMasterAI VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)

# Official OpenFX SDK (BSD-3-Clause), cloned into third_party/openfx.
set(OFX_INCLUDE ${CMAKE_SOURCE_DIR}/third_party/openfx/include)
if(NOT EXISTS ${OFX_INCLUDE}/ofxCore.h)
  message(FATAL_ERROR "OpenFX SDK not found. Run: git clone https://github.com/AcademySoftwareFoundation/openfx.git third_party/openfx")
endif()

# Phase 2: Pipeline Probe (pass-through, NOT an AI effect).
add_library(iTMasterAI_Probe MODULE src/probe/probe_plugin.cpp)
target_include_directories(iTMasterAI_Probe PRIVATE ${OFX_INCLUDE})
set_target_properties(iTMasterAI_Probe PROPERTIES PREFIX "" SUFFIX ".ofx" OUTPUT_NAME "iTMasterAI_Probe")
if(MSVC)
  target_compile_options(iTMasterAI_Probe PRIVATE /W4 /permissive-)
else()
  target_compile_options(iTMasterAI_Probe PRIVATE -Wall -Wextra)
endif()

# Tests
enable_testing()
add_executable(pixel_unit_test tests/pixel_unit_test.cpp)
add_executable(mock_host_test tests/mock_host_test.cpp)
target_include_directories(mock_host_test PRIVATE ${OFX_INCLUDE})
if(UNIX)
  target_link_libraries(mock_host_test PRIVATE ${CMAKE_DL_LIBS})
endif()
add_test(NAME pixel_unit_test COMMAND pixel_unit_test)
add_test(NAME mock_host_test COMMAND mock_host_test $<TARGET_FILE:iTMasterAI_Probe>)

# ---------------------------------------------------------------------------
# iTMaster AI Denoise (classical CPU non-local means, NOT a neural network)
# ---------------------------------------------------------------------------
find_package(Threads REQUIRED)
add_library(iTMasterAI MODULE src/denoise/denoise_plugin.cpp)
target_include_directories(iTMasterAI PRIVATE ${OFX_INCLUDE})
target_link_libraries(iTMasterAI PRIVATE Threads::Threads)
set_target_properties(iTMasterAI PROPERTIES PREFIX "" SUFFIX ".ofx" OUTPUT_NAME "iTMasterAI")
if(MSVC)
  target_compile_options(iTMasterAI PRIVATE /W4 /permissive- /O2)
else()
  target_compile_options(iTMasterAI PRIVATE -Wall -Wextra -O2)
endif()

# OFX bundle layout: iTMasterAI.ofx.bundle/Contents/<Win64|Linux-x86-64>/iTMasterAI.ofx
if(WIN32)
  set(OFX_ARCH_DIR Win64)
else()
  set(OFX_ARCH_DIR Linux-x86-64)
endif()
set(BUNDLE_DIR ${CMAKE_BINARY_DIR}/bundle/iTMasterAI.ofx.bundle/Contents/${OFX_ARCH_DIR})
add_custom_command(TARGET iTMasterAI POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E make_directory ${BUNDLE_DIR}
  COMMAND ${CMAKE_COMMAND} -E copy $<TARGET_FILE:iTMasterAI> ${BUNDLE_DIR}/iTMasterAI.ofx)

add_executable(denoise_unit_test tests/denoise_unit_test.cpp)
target_link_libraries(denoise_unit_test PRIVATE Threads::Threads)
add_executable(mock_host_denoise_test tests/mock_host_denoise_test.cpp)
target_include_directories(mock_host_denoise_test PRIVATE ${OFX_INCLUDE})
if(UNIX)
  target_link_libraries(mock_host_denoise_test PRIVATE ${CMAKE_DL_LIBS})
endif()
add_test(NAME denoise_unit_test COMMAND denoise_unit_test)
add_test(NAME mock_host_denoise_test COMMAND mock_host_denoise_test $<TARGET_FILE:iTMasterAI>)
