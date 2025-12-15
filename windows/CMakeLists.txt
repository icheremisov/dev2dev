# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# This value is used when generating builds using this plugin, so it must
# not be changed
set(PLUGIN_NAME "devtodev")

cmake_policy(SET CMP0063 NEW)

add_library(${PLUGIN_NAME} STATIC
  "devtodev_plugin.cpp"
  "devtodev_plugin.h"
)

apply_standard_settings(${PLUGIN_NAME})
set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden)

target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}")

# List of absolute paths to libraries that should be bundled with the plugin.
set(devtodev_bundled_libraries
  ""
  PARENT_SCOPE
)


