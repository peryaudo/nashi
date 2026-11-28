// SPDX-License-Identifier: Apache-2.0
// The body of a declared but unimplemented member in the Objective-C sources of the module
// ObjectiveC: NASHI_UNIMPLEMENTED("<Type.member>") reports the member through NashiRuntime's
// nashiUnimplemented and never returns.

#ifndef NASHI_OBJECTIVEC_UNIMPLEMENTED_H
#define NASHI_OBJECTIVEC_UNIMPLEMENTED_H

__attribute__((noreturn, visibility("hidden")))
extern void _NashiObjectiveCUnimplemented(const char * _Nonnull api, const char * _Nonnull file, unsigned long line);

#define NASHI_UNIMPLEMENTED(api) _NashiObjectiveCUnimplemented(api, __FILE_NAME__, __LINE__)

#endif
