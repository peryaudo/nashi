// SPDX-License-Identifier: Apache-2.0
// The basic types of Objective-C and the functions on selectors and objects, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-runtime ("Class-Definition
// Data Structures", "Instance Data Types", "Boolean Value", "Working with Selectors", "Constants")
// and https://developer.apple.com/documentation/objectivec/objective-c-data-types.
// The functions are those of the runtime library (libobjc); this file implements nothing.

#ifndef NASHI_OBJC_OBJC_H
#define NASHI_OBJC_OBJC_H

#include <objc/objc-api.h>

typedef struct objc_class *Class;

struct objc_object {
    Class _Nonnull isa OBJC_ISA_AVAILABILITY;
};

typedef struct objc_object *id;
typedef struct objc_selector *SEL;

// https://developer.apple.com/documentation/objectivec/imp: the start of the function that
// implements a method, which takes the receiver, the selector, and then the arguments of the
// method. Objective-C declares it as a function without parameters, to be cast to the type of the
// method before it is called; with the older prototypes (<objc/objc-api.h>) it is the variadic
// function the page describes, which is how Swift comes to see an OpaquePointer.
#if OBJC_OLD_DISPATCH_PROTOTYPES
typedef id _Nullable (*IMP)(id _Nonnull, SEL _Nonnull, ...);
#else
typedef void (*IMP)(void);
#endif

// https://developer.apple.com/documentation/objectivec/bool: BOOL is bool, except on a target
// for which the compiler says in __OBJC_BOOL_IS_BOOL that its Objective-C literals are signed
// char. OBJC_BOOL_DEFINED is declared as its page declares it, without a value.
#if defined(__OBJC_BOOL_IS_BOOL) && !__OBJC_BOOL_IS_BOOL
typedef signed char BOOL;
#define OBJC_BOOL_IS_BOOL 0
#define OBJC_BOOL_IS_CHAR 1
#else
typedef bool BOOL;
#define OBJC_BOOL_IS_BOOL 1
#endif
#define OBJC_BOOL_DEFINED

// https://developer.apple.com/documentation/objectivec/boolean-values: YES is 1 and NO is 0.
// They are the Boolean literals of Objective-C that the clang of Nashi's toolchain has in every
// language it compiles; their type is BOOL.
#define YES __objc_yes
#define NO __objc_no

// https://developer.apple.com/documentation/objectivec/null-values: nil is no object and Nil is
// no class. Each is the null pointer constant of the language that reads this file, unless the
// client has defined the name already.
#ifndef nil
#if defined(__cplusplus) && __cplusplus >= 201103L
#define nil nullptr
#elif defined(__cplusplus)
#define nil __null
#else
#define nil ((void *)0)
#endif
#endif
#ifndef Nil
#if defined(__cplusplus) && __cplusplus >= 201103L
#define Nil nullptr
#elif defined(__cplusplus)
#define Nil __null
#else
#define Nil ((void *)0)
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
