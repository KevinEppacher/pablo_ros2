cmake_minimum_required(VERSION 3.20)
project(test_ament_cmake)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

find_package(ament_cmake REQUIRED)

add_library(square STATIC src/square.cpp)
target_include_directories(square PUBLIC include)
install(DIRECTORY launch DESTINATION share/${PROJECT_NAME})

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  find_package(ament_cmake_mypy REQUIRED)
  find_package(ament_cmake_gtest REQUIRED)
  find_package(ament_cmake_pytest REQUIRED)

  # The automatic mypy hook cannot pass a package-specific configuration.
  list(APPEND AMENT_LINT_AUTO_EXCLUDE ament_cmake_mypy)
  set(ament_cmake_uncrustify_ADDITIONAL_ARGS CONFIG_FILE "${CMAKE_CURRENT_SOURCE_DIR}/uncrustify.cfg")
  ament_lint_auto_find_test_dependencies()
  # Ament registers cppcheck at ament_package() and skips 2.x by default.
  cmake_language(DEFER CALL set_property TEST cppcheck APPEND PROPERTY
    ENVIRONMENT "AMENT_CPPCHECK_ALLOW_SLOW_VERSIONS=1")
  ament_mypy(CONFIG_FILE "${CMAKE_CURRENT_SOURCE_DIR}/mypy.toml")

  ament_add_gtest(test_square test/test_square.cpp)
  target_link_libraries(test_square square)
  ament_add_pytest_test(test_example test/test_example.py
    APPEND_ENV "PYTHONPATH=${CMAKE_CURRENT_SOURCE_DIR}")
endif()

ament_package()
