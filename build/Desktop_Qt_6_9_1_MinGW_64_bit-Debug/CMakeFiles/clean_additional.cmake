# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "Debug")
  file(REMOVE_RECURSE
  "CMakeFiles\\appfirstProject_autogen.dir\\AutogenUsed.txt"
  "CMakeFiles\\appfirstProject_autogen.dir\\ParseCache.txt"
  "appfirstProject_autogen"
  )
endif()
