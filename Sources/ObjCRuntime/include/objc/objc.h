// SPDX-License-Identifier: Apache-2.0
// The basic types of Objective-C and the functions on selectors and objects, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-runtime ("Class-Definition
// Data Structures", "Instance Data Types", "Boolean Value", "Working with Selectors") and
// https://developer.apple.com/documentation/objectivec/objective-c-data-types.
// The functions are those of the runtime library (libobjc); this file implements nothing.

#ifndef _OBJC_OBJC_H_
#define _OBJC_OBJC_H_

#include <objc/objc-api.h>

typedef struct objc_class *Class;

struct objc_object {
    Class _Nonnull isa OBJC_ISA_AVAILABILITY;
};

typedef struct objc_object *id;
typedef struct objc_selector *SEL;
#if !OBJC_OLD_DISPATCH_PROTOTYPES
typedef void (*IMP)(void /* id, SEL, ... */);
#else
typedef id _Nullable (*IMP)(id _Nonnull, SEL _Nonnull, ...);
#endif

// BOOL is the type the compiler gives the literals YES and NO for the target, which it states
// in __OBJC_BOOL_IS_BOOL: bool, as the documentation declares it for iOS on arm64, or
// signed char.
#define OBJC_BOOL_DEFINED
#if defined(__OBJC_BOOL_IS_BOOL) && !__OBJC_BOOL_IS_BOOL
#define OBJC_BOOL_IS_BOOL 0
#define OBJC_BOOL_IS_CHAR 1
typedef signed char BOOL;
#else
#define OBJC_BOOL_IS_BOOL 1
typedef bool BOOL;
#endif

#if __has_feature(objc_bool)
#define YES __objc_yes
#define NO __objc_no
#else
#define YES ((BOOL)1)
#define NO ((BOOL)0)
#endif

#ifndef Nil
#if __has_feature(cxx_nullptr)
#define Nil nullptr
#else
#define Nil ((void *)0)
#endif
#endif

#ifndef nil
#if __has_feature(cxx_nullptr)
#define nil nullptr
#else
#define nil ((void *)0)
#endif
#endif

typedef const void *objc_objectptr_t;

// The ownership qualifiers mean something to Objective-C alone; C reads the declarations
// that carry them without.
#if !defined(__OBJC__)
#define __strong
#define __weak
#define __unsafe_unretained
#define __autoreleasing
#endif

OBJC_EXPORT const char * _Nonnull sel_getName(SEL _Nonnull sel);  // iOS 2.0
OBJC_EXPORT SEL _Nonnull sel_registerName(const char * _Nonnull str);  // iOS 2.0
OBJC_EXPORT SEL _Nonnull sel_getUid(const char * _Nonnull str);  // iOS 2.0
OBJC_EXPORT BOOL sel_isMapped(SEL _Nonnull sel);  // iOS 2.0
OBJC_EXPORT const char * _Nonnull object_getClassName(id _Nullable obj);  // iOS 2.0
OBJC_EXPORT void * _Nullable object_getIndexedIvars(id _Nullable obj);  // iOS 2.0

#endif
