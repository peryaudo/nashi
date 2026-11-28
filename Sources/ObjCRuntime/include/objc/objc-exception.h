// SPDX-License-Identifier: Apache-2.0
// The functions of Objective-C exceptions, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-functions and
// https://developer.apple.com/documentation/objectivec/objective-c-data-types.
// objc_addExceptionHandler and objc_removeExceptionHandler are for macOS alone and are
// not declared.

#ifndef NASHI_OBJC_OBJC_EXCEPTION_H
#define NASHI_OBJC_OBJC_EXCEPTION_H

#include <objc/objc.h>

typedef id _Nonnull (*objc_exception_preprocessor)(id _Nonnull exception);
typedef int (*objc_exception_matcher)(Class _Nonnull catch_type, id _Nonnull exception);
typedef void (*objc_uncaught_exception_handler)(id _Null_unspecified exception);

OBJC_EXPORT void objc_exception_throw(id _Nonnull exception) OBJC_NORETURN;  // iOS 2.0
OBJC_EXPORT void objc_exception_rethrow(void) OBJC_NORETURN;  // iOS 2.0
OBJC_EXPORT id _Nonnull objc_begin_catch(void * _Nonnull exc_buf);  // iOS 2.0
OBJC_EXPORT void objc_end_catch(void);  // iOS 2.0
OBJC_EXPORT void objc_terminate(void) OBJC_NORETURN;  // iOS 6.0
OBJC_EXPORT objc_exception_preprocessor _Nonnull objc_setExceptionPreprocessor(objc_exception_preprocessor _Nonnull fn);  // iOS 2.0
OBJC_EXPORT objc_exception_matcher _Nonnull objc_setExceptionMatcher(objc_exception_matcher _Nonnull fn);  // iOS 2.0
OBJC_EXPORT objc_uncaught_exception_handler _Nonnull objc_setUncaughtExceptionHandler(objc_uncaught_exception_handler _Nonnull fn);  // iOS 2.0

#endif
