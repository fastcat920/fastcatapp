cmake_minimum_required(VERSION 3.14)
project(fastcat_quickjs_arm64 LANGUAGES C CXX)

include(FetchContent)
FetchContent_Declare(fastcat_flutter_qjs
  GIT_REPOSITORY https://github.com/ekibun/flutter_qjs.git
  GIT_TAG 32aac42c194bd9631fb44e0582e6fde1778807d0
  GIT_SUBMODULES cxx/quickjs
)
FetchContent_MakeAvailable(fastcat_flutter_qjs)

set(bridge_dir "${fastcat_flutter_qjs_SOURCE_DIR}/cxx")
include("${bridge_dir}/quickjs.cmake")
# MSVC exposes stack allocation as the _alloca intrinsic on ARM64.
if(MSVC)
  target_compile_definitions(quickjs PRIVATE alloca=_alloca)
  target_compile_options(quickjs PRIVATE /FImalloc.h)
endif()
add_library(fastcat_quickjs_bridge SHARED "${bridge_dir}/ffi.cpp")
target_link_libraries(fastcat_quickjs_bridge PRIVATE quickjs)
target_compile_features(fastcat_quickjs_bridge PRIVATE cxx_std_17)
set_target_properties(fastcat_quickjs_bridge PROPERTIES OUTPUT_NAME quickjs_c_bridge)
