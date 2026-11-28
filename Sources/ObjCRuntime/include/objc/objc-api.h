// SPDX-License-Identifier: Apache-2.0
// The macros the headers of the Objective-C runtime are written with, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-macros and
// https://developer.apple.com/documentation/objectivec/objective-c-constants.
// Macros for garbage collection and for macOS alone are not declared: iOS has neither.
// The pages name each macro and say what it is for; what each expands to here is written for
// the clang of Nashi's toolchain.

#ifndef NASHI_OBJC_OBJC_API_H
#define NASHI_OBJC_OBJC_API_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#define OBJC_API_VERSION 2
#define OBJC_NO_GC 1
#define OBJC_NO_GC_API 1
// https://developer.apple.com/documentation/objectivec/dispatch-function-prototypes: when this
// is 0, IMP and the functions that send a message are declared without parameters and are cast
// to the type of the method before a call (<objc/objc.h>, <objc/message.h>). C and Objective-C
// get 0, as the pages of those declarations show them. Swift gets 1, the value it has there in
// Apple's objc4 sources (a fact read in runtime/objc-api.h, not a text taken from it); IMP is
// then a pointer to a variadic function, which Swift imports as the documented OpaquePointer.
#if defined(OBJC_OLD_DISPATCH_PROTOTYPES)
// The client has chosen.
#elif defined(__swift__)
#define OBJC_OLD_DISPATCH_PROTOTYPES 1
#else
#define OBJC_OLD_DISPATCH_PROTOTYPES 0
#endif
#define NS_ENFORCE_NSOBJECT_DESIGNATED_INITIALIZER 1

// https://developer.apple.com/documentation/objectivec/objc_extern and
// https://developer.apple.com/documentation/objectivec/objc_export declare the two macros
// without a value. What they stand for is read from the pages of the functions they precede in
// these headers: each of those pages, such as
// https://developer.apple.com/documentation/objectivec/objc_setassociatedobject(_:_:_:_:),
// shows its Objective-C declaration beginning with `extern`. The functions are C functions of
// libobjc, so C++ and Objective-C++ are told by a linkage specification to use the names as C
// does; C has no such specification and C++ needs it, which leaves one definition per language.
#ifdef __cplusplus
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

// https://developer.apple.com/documentation/objectivec/objc_enum and
// https://developer.apple.com/documentation/objectivec/objc_options declare the two macros with
// the parameters (_type, _name) and say no more. They are used as
// https://developer.apple.com/documentation/swift/grouping-related-objective-c-constants shows
// NS_ENUM and NS_OPTIONS used, `typedef OBJC_ENUM(<integer type>, <name>) { <constants> };`:
// that is a fact read in Apple's objc4 sources (runtime/runtime.h) and in swiftlang/swift
// (lib/ClangImporter/ImportEnumInfo.cpp imports an enumeration by the name of the macro that
// declared it, these two among them). What stands between `typedef` and the braces follows
// from that use and from the compiler:
// - In Objective-C, which is also what Swift reads, the type is an enumeration of the name:
//   it is declared as the type's name and then begun again, the one way to do both in that
//   place. What the page says of each kind is said with the attributes clang documents
//   (swiftlang/llvm-project, clang/include/clang/Basic/AttrDocs.td): a variable of an
//   enumeration may hold a value that is none of its constants (enum_extensibility(open)),
//   and options are combined (flag_enum).
// - Outside Objective-C the clang of the toolchain refuses an enumeration with a type that
//   is declared as a name before it is begun (its diagnostic elaborated-enum-base): the name
//   is the integer type, and the constants are an enumeration of that type without a name.
// - C++ gives the combination of two enumerators an integer type, which an enumeration does
//   not take back, so an option type is the integer type in Objective-C++ too.
#ifdef __OBJC__
#define OBJC_ENUM(_type, _name) enum __attribute__((enum_extensibility(open))) _name : _type _name; enum _name : _type
#else
#define OBJC_ENUM(_type, _name) _type _name; enum : _type
#endif
#if defined(__OBJC__) && !defined(__cplusplus)
#define OBJC_OPTIONS(_type, _name) enum __attribute__((flag_enum)) _name : _type _name; enum _name : _type
#else
#define OBJC_OPTIONS(_type, _name) _type _name; enum __attribute__((flag_enum)) : _type
#endif

#endif
