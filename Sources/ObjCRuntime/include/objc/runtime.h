// SPDX-License-Identifier: Apache-2.0
// The functions and types of the Objective-C runtime, declared from
// https://developer.apple.com/documentation/objectivec/objective-c-runtime and
// https://developer.apple.com/documentation/objectivec/objective-c-functions:
// every function those pages list as available on iOS and not deprecated, with the iOS
// version that introduced it. Nullability is that of each function's Swift declaration.
// A function for which the documentation states no Swift declaration is unavailable in Swift.
// The functions are those of the runtime library (libobjc); this file implements nothing.
// The declarations stand under the topics of the first page, in its order.

#ifndef NASHI_OBJC_RUNTIME_H
#define NASHI_OBJC_RUNTIME_H

#include <objc/objc.h>

#if defined(__OBJC__)
@class Protocol;
#else
typedef struct objc_object Protocol;
#endif

#define OBJC_NO_SWIFT OBJC_SWIFT_UNAVAILABLE("the documentation states no Swift declaration")

// Topic: Class-Definition Data Structures

typedef struct objc_method *Method;
typedef struct objc_ivar *Ivar;
typedef struct objc_category *Category;
typedef struct objc_property *objc_property_t;

struct objc_method_description {
    SEL _Nullable name;
    char * _Nullable types;
};

typedef struct {
    const char * _Nonnull name;
    const char * _Nonnull value;
} objc_property_attribute_t;

// Topic: Working with Classes

OBJC_EXPORT const char * _Nonnull class_getName(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT Class _Nullable class_getSuperclass(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT BOOL class_isMetaClass(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT size_t class_getInstanceSize(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT Ivar _Nullable class_getInstanceVariable(Class _Nullable cls, const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT Ivar _Nullable class_getClassVariable(Class _Nullable cls, const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT BOOL class_addIvar(Class _Nullable cls, const char * _Nonnull name, size_t size, uint8_t alignment, const char * _Nullable types);  // iOS 2.0
OBJC_EXPORT Ivar _Nonnull * _Nullable class_copyIvarList(Class _Nullable cls, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT const uint8_t * _Nullable class_getIvarLayout(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT void class_setIvarLayout(Class _Nullable cls, const uint8_t * _Nullable layout);  // iOS 2.0
OBJC_EXPORT const uint8_t * _Nullable class_getWeakIvarLayout(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT void class_setWeakIvarLayout(Class _Nullable cls, const uint8_t * _Nullable layout);  // iOS 2.0
OBJC_EXPORT objc_property_t _Nullable class_getProperty(Class _Nullable cls, const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT objc_property_t _Nonnull * _Nullable class_copyPropertyList(Class _Nullable cls, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT BOOL class_addMethod(Class _Nullable cls, SEL _Nonnull name, IMP _Nonnull imp, const char * _Nullable types);  // iOS 2.0
OBJC_EXPORT Method _Nullable class_getInstanceMethod(Class _Nullable cls, SEL _Nonnull name);  // iOS 2.0
OBJC_EXPORT Method _Nullable class_getClassMethod(Class _Nullable cls, SEL _Nonnull name);  // iOS 2.0
OBJC_EXPORT Method _Nonnull * _Nullable class_copyMethodList(Class _Nullable cls, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT IMP _Nullable class_replaceMethod(Class _Nullable cls, SEL _Nonnull name, IMP _Nonnull imp, const char * _Nullable types);  // iOS 2.0
OBJC_EXPORT IMP _Nullable class_getMethodImplementation(Class _Nullable cls, SEL _Nonnull name);  // iOS 2.0
OBJC_EXPORT BOOL class_respondsToSelector(Class _Nullable cls, SEL _Nonnull sel);  // iOS 2.0
OBJC_EXPORT BOOL class_addProtocol(Class _Nullable cls, Protocol * _Nonnull protocol);  // iOS 2.0
OBJC_EXPORT BOOL class_addProperty(Class _Nullable cls, const char * _Nonnull name, const objc_property_attribute_t * _Nullable attributes, unsigned int attributeCount);  // iOS 4.3
OBJC_EXPORT void class_replaceProperty(Class _Nullable cls, const char * _Nonnull name, const objc_property_attribute_t * _Nullable attributes, unsigned int attributeCount);  // iOS 4.3
OBJC_EXPORT BOOL class_conformsToProtocol(Class _Nullable cls, Protocol * _Nullable protocol);  // iOS 2.0
OBJC_EXPORT Protocol * __unsafe_unretained _Nonnull * _Nullable class_copyProtocolList(Class _Nullable cls, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT int class_getVersion(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT void class_setVersion(Class _Nullable cls, int version);  // iOS 2.0
OBJC_EXPORT Class _Nonnull objc_getFutureClass(const char * _Nonnull name) OBJC_NO_SWIFT;  // iOS 2.0

// Topic: Adding Classes

OBJC_EXPORT Class _Nullable objc_allocateClassPair(Class _Nullable superclass, const char * _Nonnull name, size_t extraBytes);  // iOS 2.0
OBJC_EXPORT void objc_disposeClassPair(Class _Nonnull cls);  // iOS 2.0
OBJC_EXPORT void objc_registerClassPair(Class _Nonnull cls);  // iOS 2.0
OBJC_EXPORT Class _Nonnull objc_duplicateClass(Class _Nonnull original, const char * _Nonnull name, size_t extraBytes);  // iOS 2.0

// Topic: Instantiating Classes

OBJC_EXPORT id _Nullable class_createInstance(Class _Nullable cls, size_t extraBytes) OBJC_RETURNS_RETAINED;  // iOS 2.0
OBJC_EXPORT id _Nullable objc_constructInstance(Class _Nullable cls, void * _Nullable bytes) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 3.0
OBJC_EXPORT void * _Nullable objc_destructInstance(id _Nullable obj) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 3.0

// Topic: Working with Instances

OBJC_EXPORT id _Nullable object_copy(id _Nullable obj, size_t size) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 2.0
OBJC_EXPORT id _Nullable object_dispose(id _Nullable obj) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 2.0
OBJC_EXPORT Ivar _Nullable object_setInstanceVariable(id _Nullable obj, const char * _Nonnull name, void * _Nullable value) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 2.0
OBJC_EXPORT Ivar _Nullable object_setInstanceVariableWithStrongDefault(id _Nullable obj, const char * _Nonnull name, void * _Nullable value) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 10.0
OBJC_EXPORT Ivar _Nullable object_getInstanceVariable(id _Nullable obj, const char * _Nonnull name, void * _Nullable * _Nullable outValue) OBJC_NO_SWIFT OBJC_ARC_UNAVAILABLE;  // iOS 2.0
OBJC_EXPORT id _Nullable object_getIvar(id _Nullable obj, Ivar _Nonnull ivar);  // iOS 2.0
OBJC_EXPORT void object_setIvar(id _Nullable obj, Ivar _Nonnull ivar, id _Nullable value);  // iOS 2.0
OBJC_EXPORT void object_setIvarWithStrongDefault(id _Nullable obj, Ivar _Nonnull ivar, id _Nullable value);  // iOS 10.0
OBJC_EXPORT Class _Nullable object_getClass(id _Nullable obj);  // iOS 2.0
OBJC_EXPORT Class _Nullable object_setClass(id _Nullable obj, Class _Nonnull cls);  // iOS 2.0
OBJC_EXPORT BOOL object_isClass(id _Nullable obj);  // iOS 8.0

// Topic: Obtaining Class Definitions

OBJC_EXPORT int objc_getClassList(Class _Nonnull * _Nullable buffer, int bufferCount);  // iOS 2.0
OBJC_EXPORT Class __unsafe_unretained _Nonnull * _Nullable objc_copyClassList(unsigned int * _Nullable outCount);  // iOS 3.1
OBJC_EXPORT Class _Nullable objc_lookUpClass(const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT id _Null_unspecified objc_getClass(const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT Class _Nonnull objc_getRequiredClass(const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT id _Null_unspecified objc_getMetaClass(const char * _Nonnull name);  // iOS 2.0
#if __has_feature(blocks)
OBJC_EXPORT void objc_enumerateClasses(const void * _Nullable image, const char * _Nullable namePrefix, Protocol * _Nullable conformingTo, Class _Nullable subclassing,
                                       void (^ _Nonnull OBJC_NOESCAPE block)(Class _Nonnull aClass, BOOL * _Nonnull stop)) OBJC_NO_SWIFT;  // iOS 16.0
#endif

// Topic: Working with Instance Variables

OBJC_EXPORT const char * _Nullable ivar_getName(Ivar _Nonnull v);  // iOS 2.0
OBJC_EXPORT const char * _Nullable ivar_getTypeEncoding(Ivar _Nonnull v);  // iOS 2.0
OBJC_EXPORT ptrdiff_t ivar_getOffset(Ivar _Nonnull v);  // iOS 2.0

// Topic: Associative References

// https://developer.apple.com/documentation/objectivec/objc_associationpolicy declares
// `enum objc_AssociationPolicy : uintptr_t` and lists five cases in this order; Swift has it as
// an enumeration whose initializer takes a raw value and can fail, which is what clang's
// enum_extensibility(open) says. The page of objc_setAssociatedObject names the type without
// `enum`, hence the type definition. Neither the page nor the pages of the cases state a value:
// each value is the number libobjc knows the policy by, a fact read in Apple's objc4 sources
// (runtime/runtime.h).
enum __attribute__((enum_extensibility(open))) objc_AssociationPolicy : uintptr_t {
    OBJC_ASSOCIATION_ASSIGN = 0,
    OBJC_ASSOCIATION_COPY = 771,
    OBJC_ASSOCIATION_COPY_NONATOMIC = 3,
    OBJC_ASSOCIATION_RETAIN = 769,
    OBJC_ASSOCIATION_RETAIN_NONATOMIC = 1
};
typedef enum objc_AssociationPolicy objc_AssociationPolicy;

OBJC_EXPORT void objc_setAssociatedObject(id _Nonnull object, const void * _Nonnull key, id _Nullable value, objc_AssociationPolicy policy);  // iOS 3.1
OBJC_EXPORT id _Nullable objc_getAssociatedObject(id _Nonnull object, const void * _Nonnull key);  // iOS 3.1
OBJC_EXPORT void objc_removeAssociatedObjects(id _Nonnull object);  // iOS 3.1

// Topic: Working with Methods

OBJC_EXPORT SEL _Nonnull method_getName(Method _Nonnull m);  // iOS 2.0
OBJC_EXPORT IMP _Nonnull method_getImplementation(Method _Nonnull m);  // iOS 2.0
OBJC_EXPORT const char * _Nullable method_getTypeEncoding(Method _Nonnull m);  // iOS 2.0
OBJC_EXPORT char * _Nonnull method_copyReturnType(Method _Nonnull m);  // iOS 2.0
OBJC_EXPORT char * _Nullable method_copyArgumentType(Method _Nonnull m, unsigned int index);  // iOS 2.0
OBJC_EXPORT void method_getReturnType(Method _Nonnull m, char * _Nonnull dst, size_t dst_len);  // iOS 2.0
OBJC_EXPORT unsigned int method_getNumberOfArguments(Method _Nonnull m);  // iOS 2.0
OBJC_EXPORT void method_getArgumentType(Method _Nonnull m, unsigned int index, char * _Nullable dst, size_t dst_len);  // iOS 2.0
OBJC_EXPORT IMP _Nonnull method_setImplementation(Method _Nonnull m, IMP _Nonnull imp);  // iOS 2.0
OBJC_EXPORT void method_exchangeImplementations(Method _Nonnull m1, Method _Nonnull m2);  // iOS 2.0

// Topic: Working with Libraries

struct mach_header;
typedef void (*objc_func_loadImage)(const struct mach_header * _Nonnull header);
#define OBJC_ADDLOADIMAGEFUNC_DEFINED 1

OBJC_EXPORT const char * _Nonnull * _Nonnull objc_copyImageNames(unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT const char * _Nullable class_getImageName(Class _Nullable cls);  // iOS 2.0
OBJC_EXPORT const char * _Nonnull * _Nullable objc_copyClassNamesForImage(const char * _Nonnull image, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT void objc_addLoadImageFunc(objc_func_loadImage _Nonnull func);  // iOS 13.0

// Topic: Working with Selectors

OBJC_EXPORT BOOL sel_isEqual(SEL _Nonnull lhs, SEL _Nonnull rhs);  // iOS 2.0

// Topic: Working with Protocols

OBJC_EXPORT Protocol * _Nullable objc_getProtocol(const char * _Nonnull name);  // iOS 2.0
OBJC_EXPORT Protocol * __unsafe_unretained _Nonnull * _Nullable objc_copyProtocolList(unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT Protocol * _Nullable objc_allocateProtocol(const char * _Nonnull name);  // iOS 4.3
OBJC_EXPORT void objc_registerProtocol(Protocol * _Nonnull proto);  // iOS 4.3
OBJC_EXPORT void protocol_addMethodDescription(Protocol * _Nonnull proto, SEL _Nonnull name, const char * _Nullable types, BOOL isRequiredMethod, BOOL isInstanceMethod);  // iOS 4.3
OBJC_EXPORT void protocol_addProtocol(Protocol * _Nonnull proto, Protocol * _Nonnull addition);  // iOS 4.3
OBJC_EXPORT void protocol_addProperty(Protocol * _Nonnull proto, const char * _Nonnull name, const objc_property_attribute_t * _Nullable attributes, unsigned int attributeCount, BOOL isRequiredProperty, BOOL isInstanceProperty);  // iOS 4.3
OBJC_EXPORT const char * _Nonnull protocol_getName(Protocol * _Nonnull proto);  // iOS 2.0
OBJC_EXPORT BOOL protocol_isEqual(Protocol * _Nullable proto, Protocol * _Nullable other);  // iOS 2.0
OBJC_EXPORT struct objc_method_description * _Nullable protocol_copyMethodDescriptionList(Protocol * _Nonnull proto, BOOL isRequiredMethod, BOOL isInstanceMethod, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT struct objc_method_description protocol_getMethodDescription(Protocol * _Nonnull proto, SEL _Nonnull aSel, BOOL isRequiredMethod, BOOL isInstanceMethod);  // iOS 2.0
OBJC_EXPORT objc_property_t _Nonnull * _Nullable protocol_copyPropertyList(Protocol * _Nonnull proto, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT objc_property_t _Nonnull * _Nullable protocol_copyPropertyList2(Protocol * _Nonnull proto, unsigned int * _Nullable outCount, BOOL isRequiredProperty, BOOL isInstanceProperty);  // iOS 10.0
OBJC_EXPORT objc_property_t _Nullable protocol_getProperty(Protocol * _Nonnull proto, const char * _Nonnull name, BOOL isRequiredProperty, BOOL isInstanceProperty);  // iOS 2.0
OBJC_EXPORT Protocol * __unsafe_unretained _Nonnull * _Nullable protocol_copyProtocolList(Protocol * _Nonnull proto, unsigned int * _Nullable outCount);  // iOS 2.0
OBJC_EXPORT BOOL protocol_conformsToProtocol(Protocol * _Nullable proto, Protocol * _Nullable other);  // iOS 2.0

// Topic: Working with Properties

OBJC_EXPORT const char * _Nonnull property_getName(objc_property_t _Nonnull property);  // iOS 2.0
OBJC_EXPORT const char * _Nullable property_getAttributes(objc_property_t _Nonnull property);  // iOS 2.0
OBJC_EXPORT char * _Nullable property_copyAttributeValue(objc_property_t _Nonnull property, const char * _Nonnull attributeName);  // iOS 4.3
OBJC_EXPORT objc_property_attribute_t * _Nullable property_copyAttributeList(objc_property_t _Nonnull property, unsigned int * _Nullable outCount);  // iOS 4.3

// Topic: Using Objective-C Language Features

OBJC_EXPORT void objc_enumerationMutation(id _Nonnull obj);  // iOS 2.0
OBJC_EXPORT void objc_setEnumerationMutationHandler(void (* _Nullable handler)(id _Nonnull));  // iOS 2.0
OBJC_EXPORT IMP _Nonnull imp_implementationWithBlock(id _Nonnull block);  // iOS 4.3
OBJC_EXPORT id _Nullable imp_getBlock(IMP _Nonnull anImp);  // iOS 4.3
OBJC_EXPORT BOOL imp_removeBlock(IMP _Nonnull anImp);  // iOS 4.3
OBJC_EXPORT id _Nullable objc_loadWeak(id _Nullable * _Nonnull location);  // iOS 5.0
OBJC_EXPORT id _Nullable objc_storeWeak(id _Nullable * _Nonnull location, id _Nullable obj);  // iOS 5.0

// Hooks (https://developer.apple.com/documentation/objectivec/objective-c-data-types)

typedef BOOL (*objc_hook_getClass)(const char * _Nonnull name, Class _Nullable * _Nonnull outClass);
typedef BOOL (*objc_hook_getImageName)(Class _Nonnull cls, const char * _Nullable * _Nonnull outImageName);
typedef const char * _Nullable (*objc_hook_lazyClassNamer)(Class _Nonnull cls);
#define OBJC_GETCLASSHOOK_DEFINED 1
#define OBJC_SETHOOK_LAZYCLASSNAMER_DEFINED 1
#define OBJC_REALIZECLASSFROMSWIFT_DEFINED 1

OBJC_EXPORT void objc_setHook_getClass(objc_hook_getClass _Nonnull newValue, objc_hook_getClass _Nullable * _Nonnull outOldValue);  // iOS 12.2
OBJC_EXPORT void objc_setHook_getImageName(objc_hook_getImageName _Nonnull newValue, objc_hook_getImageName _Nullable * _Nonnull outOldValue);  // iOS 12.0
OBJC_EXPORT void objc_setHook_lazyClassNamer(objc_hook_lazyClassNamer _Nonnull newValue, objc_hook_lazyClassNamer _Nonnull * _Nonnull oldOutValue);  // iOS 14.0

OBJC_EXPORT void objc_setForwardHandler(void * _Nonnull fwd, void * _Nonnull fwd_stret);  // iOS 2.0

#endif
