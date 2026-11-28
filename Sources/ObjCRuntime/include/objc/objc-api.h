// SPDX-License-Identifier: Apache-2.0
// The macros the headers of the Objective-C runtime are written with, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-macros and
// https://developer.apple.com/documentation/objectivec/objective-c-constants.
// Macros for garbage collection and for macOS alone are not declared: iOS has neither.

#ifndef _OBJC_OBJC_API_H_
#define _OBJC_OBJC_API_H_

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#define OBJC_API_VERSION 2
#define OBJC_NO_GC 1
#define OBJC_NO_GC_API 1
// In Swift IMP is an opaque pointer, which a pointer to a variadic function is imported as;
// in Objective-C the dispatch functions take no parameters and are cast before a call. The
// switch between the two is the one Apple's objc4 sources use (objc-api.h).
#if !defined(OBJC_OLD_DISPATCH_PROTOTYPES)
#if __swift__
#define OBJC_OLD_DISPATCH_PROTOTYPES 1
#else
#define OBJC_OLD_DISPATCH_PROTOTYPES 0
#endif
#endif
#define NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER 1

#if defined(__cplusplus)
#define OBJC_EXTERN extern "C"
#else
#define OBJC_EXTERN extern
#endif
#define OBJC_VISIBLE __attribute__((visibility("default")))
#define OBJC_EXPORT OBJC_EXTERN OBJC_VISIBLE
#define OBJC_IMPORT extern
#define OBJC_INLINE __inline
#define OBJC_NORETURN __attribute__((noreturn))
#define OBJC_COLD __attribute__((cold))
#define OBJC_NOT_TAIL_CALLED __attribute__((not_tail_called))
#define OBJC_NOESCAPE __attribute__((noescape))
#define OBJC_RETURNS_RETAINED __attribute__((ns_returns_retained))
#define OBJC_REFINED_FOR_SWIFT __attribute__((swift_private))
#define OBJC_ROOT_CLASS __attribute__((objc_root_class))
#define OBJC_DEPRECATED(_msg) __attribute__((deprecated(_msg)))
#define OBJC_UNAVAILABLE(_msg) __attribute__((unavailable(_msg)))
#define OBJC_SWIFT_UNAVAILABLE(_msg) __attribute__((availability(swift, unavailable, message = _msg)))
#define OBJC_ISA_AVAILABILITY __attribute__((deprecated))
#define NS_DESIGNATED_INITIALIZER __attribute__((objc_designated_initializer))

#if defined(__OBJC__) && __has_feature(objc_arc)
#define OBJC_ARC_UNAVAILABLE __attribute__((unavailable("not available in automatic reference counting mode")))
#else
#define OBJC_ARC_UNAVAILABLE
#endif

#define OBJC_ENUM(_type, _name) enum _name : _type _name; enum _name : _type
#define OBJC_OPTIONS(_type, _name) enum __attribute__((flag_enum)) _name : _type _name; enum __attribute__((flag_enum)) _name : _type

#endif
