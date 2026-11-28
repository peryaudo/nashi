// SPDX-License-Identifier: Apache-2.0
// The body of a declared but unimplemented member in Foundation's Objective-C sources:
// NASHI_UNIMPLEMENTED("<Type.member>") reports the member through NashiRuntime's
// nashiUnimplemented and never returns.

#ifndef NASHI_FOUNDATION_UNIMPLEMENTED_H
#define NASHI_FOUNDATION_UNIMPLEMENTED_H

__attribute__((noreturn, visibility("hidden")))
extern void _NashiFoundationUnimplemented(const char * _Nonnull api, const char * _Nonnull file, unsigned long line);

#define NASHI_UNIMPLEMENTED(api) _NashiFoundationUnimplemented(api, __FILE_NAME__, __LINE__)

#endif
