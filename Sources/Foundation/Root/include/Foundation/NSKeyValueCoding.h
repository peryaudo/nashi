// SPDX-License-Identifier: Apache-2.0
// Key-value coding of the root class, declared from
// https://developer.apple.com/documentation/objectivec/nskeyvaluecoding and the pages of its
// members (docs/spec/Foundation/KVC.md). The category gives every NSObject the default
// implementation; NSArray, NSDictionary and NSSet declare their own `valueForKey:` and
// `setValue:forKey:` in their headers.
//
// What Objective-C cannot express here is Swift's own (Sources/Foundation/Root/KeyValueCoding.swift):
// `mutableOrderedSetValue(forKey:)` and `mutableOrderedSetValue(forKeyPath:)`, whose result class
// NSMutableOrderedSet is a Swift class, `NSExceptionName.undefinedKeyException`, the eleven
// operator constants of NSKeyValueOperator and `NSKeyValueValidationError`.

#ifndef _FOUNDATION_NSKEYVALUECODING_H_
#define _FOUNDATION_NSKEYVALUECODING_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSDictionary.h>
#include <Foundation/NSError.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSSet.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

typedef NSString *NSKeyValueOperator __attribute__((swift_newtype(enum)));

@interface NSObject (NSKeyValueCoding)

@property (class, readonly) BOOL accessInstanceVariablesDirectly;

- (nullable id)valueForKey:(nonnull NSString *)key;
- (void)setValue:(nullable id)value forKey:(nonnull NSString *)key;
- (BOOL)validateValue:(inout id _Nullable * _Nonnull)ioValue forKey:(nonnull NSString *)inKey error:(out NSError * _Nullable * _Nullable)outError;

- (nonnull NSMutableArray *)mutableArrayValueForKey:(nonnull NSString *)key;
- (nonnull NSMutableSet *)mutableSetValueForKey:(nonnull NSString *)key;

- (nullable id)valueForKeyPath:(nonnull NSString *)keyPath;
- (void)setValue:(nullable id)value forKeyPath:(nonnull NSString *)keyPath;
- (BOOL)validateValue:(inout id _Nullable * _Nonnull)ioValue forKeyPath:(nonnull NSString *)inKeyPath error:(out NSError * _Nullable * _Nullable)outError;
- (nonnull NSMutableArray *)mutableArrayValueForKeyPath:(nonnull NSString *)keyPath;
- (nonnull NSMutableSet *)mutableSetValueForKeyPath:(nonnull NSString *)keyPath;

- (nullable id)valueForUndefinedKey:(nonnull NSString *)key;
- (void)setValue:(nullable id)value forUndefinedKey:(nonnull NSString *)key;
- (void)setNilValueForKey:(nonnull NSString *)key;

- (nonnull NSDictionary<NSString *, id> *)dictionaryWithValuesForKeys:(nonnull NSArray<NSString *> *)keys;
- (void)setValuesForKeysWithDictionary:(nonnull NSDictionary<NSString *, id> *)keyedValues
    __attribute__((swift_name("setValuesForKeys(_:)")));

@end

#endif

#endif
