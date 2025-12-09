cmake_minimum_required(VERSION 3.20)
project(Taller2_FC C)

set(CMAKE_C_STANDARD 11)

add_executable(Taller2_FC
        main.c
        ast.h
        parser.tab.c
        lex.yy.c
)

set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
        parser.y
        lexer.l
)
