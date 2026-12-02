// SPDX-License-Identifier: Apache-2.0
// The C library's printf for one specifier and one argument, for StringFormat.swift. A Swift
// source cannot hand the C library a list of arguments on this target: the standard library
// lays the list out as iOS does and glibc reads it as Linux does (docs/known-gaps.md). Each
// function answers what snprintf answers.

#include <stdio.h>

#pragma clang diagnostic ignored "-Wformat-nonliteral"

int _NashiFormatInteger(char *buffer, long capacity, const char *specifier, long long value) {
    return snprintf(buffer, (size_t)capacity, specifier, value);
}

int _NashiFormatCharacter(char *buffer, long capacity, const char *specifier, int value) {
    return snprintf(buffer, (size_t)capacity, specifier, value);
}

int _NashiFormatDouble(char *buffer, long capacity, const char *specifier, double value) {
    return snprintf(buffer, (size_t)capacity, specifier, value);
}

int _NashiFormatPointer(char *buffer, long capacity, const char *specifier, const void *value) {
    return snprintf(buffer, (size_t)capacity, specifier, value);
}
