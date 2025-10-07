project(DynamoRIO)
cmake_minimum_required(VERSION 3.22)

add_library(main SHARED main.c)
find_package(DynamoRIO)
if (NOT DynamoRIO_FOUND)
  message(FATAL_ERROR "DynamoRIO package required to build")
endif(NOT DynamoRIO_FOUND)
configure_DynamoRIO_client(main)
