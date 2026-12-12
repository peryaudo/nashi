// SPDX-License-Identifier: Apache-2.0
// The dictionary classes, declared from https://developer.apple.com/documentation/foundation/nsdictionary
// and https://developer.apple.com/documentation/foundation/nsmutabledictionary and the pages of
// their members (docs/spec/Foundation/NSDictionary.md). Each class is the abstract head of a
// class cluster: NSDictionary's primitive members are `initWithObjects:forKeys:count:`,
// `count`, `objectForKey:` and `keyEnumerator`, NSMutableDictionary adds `setObject:forKey:` and
// `removeObjectForKey:`, and every other member works through them (D5).
//
// What Objective-C cannot express is Swift's own (Dictionary.swift): the members whose types
// are Swift types (the comparator of `keysSortedByValue`, the set of `keysOfEntries`, the file
// accessors that answer Date and String), the members the pages give only to Swift
// (`init(dictionaryLiteral:)`, the subscripts with a key of type Any, `makeIterator()`), and
// the members that write and read property-list files.
//
// Swift converts between NSDictionary and Dictionary by the conformance of Dictionary to
// _ObjectiveCBridgeable (ThirdParty/swift-overlay/Sources/Foundation/Bridging.swift); `swift_bridge` makes the
// importer write `[AnyHashable : Any]` where a declaration names the class.

#ifndef _FOUNDATION_NSDICTIONARY_H_
#define _FOUNDATION_NSDICTIONARY_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSEnumerator.h>
#include <Foundation/NSFastEnumeration.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

OBJC_VISIBLE
__attribute__((swift_bridge("Swift.Dictionary")))
@interface NSDictionary<__covariant KeyType, __covariant ObjectType> : NSObject <NSCopying, NSMutableCopying, NSFastEnumeration>

@property (readonly) NSUInteger count;
- (nullable ObjectType)objectForKey:(nonnull KeyType)aKey;
- (nonnull NSEnumerator<KeyType> *)keyEnumerator;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithObjects:(const ObjectType _Nonnull [_Nullable])objects
                                forKeys:(const KeyType <NSCopying> _Nonnull [_Nullable])keys
                                  count:(NSUInteger)cnt NS_DESIGNATED_INITIALIZER;

- (nonnull instancetype)initWithObjects:(nonnull NSArray<ObjectType> *)objects forKeys:(nonnull NSArray<KeyType <NSCopying>> *)keys;
- (nonnull instancetype)initWithObject:(nonnull ObjectType)object forKey:(nonnull KeyType <NSCopying>)key;
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<KeyType, ObjectType> *)otherDictionary;
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<KeyType, ObjectType> *)otherDictionary copyItems:(BOOL)flag;
// The dictionary a file holds, for the initializers of Swift that read one: an NSDictionary is
// `contents` itself, and an instance of any other class gets its entries. No public declaration.
- (nonnull instancetype)initWithNashiContents:(nonnull id)contents __attribute__((swift_private));

+ (nonnull id)sharedKeySetForKeys:(nonnull NSArray<KeyType <NSCopying>> *)keys;

@property (readonly, copy, nonnull) NSArray<KeyType> *allKeys;
- (nonnull NSArray<KeyType> *)allKeysForObject:(nonnull ObjectType)anObject;
@property (readonly, copy, nonnull) NSArray<ObjectType> *allValues;
- (nullable ObjectType)valueForKey:(nonnull NSString *)key;
- (nonnull NSArray<ObjectType> *)objectsForKeys:(nonnull NSArray<KeyType> *)keys notFoundMarker:(nonnull ObjectType)marker;
- (nullable ObjectType)objectForKeyedSubscript:(nonnull KeyType <NSCopying>)key;
- (nonnull NSEnumerator<ObjectType> *)objectEnumerator;

- (BOOL)isEqualToDictionary:(nonnull NSDictionary<KeyType, ObjectType> *)otherDictionary;

// A client compiled without blocks sees the rest of the class. Swift sees the two methods
// through Dictionary.swift.
#if __BLOCKS__
- (void)enumerateKeysAndObjectsUsingBlock:(void (__attribute__((noescape)) ^ _Nonnull)(KeyType _Nonnull key, ObjectType _Nonnull obj, BOOL * _Nonnull stop))block
    __attribute__((swift_private));
- (void)enumerateKeysAndObjectsWithOptions:(NSEnumerationOptions)opts
                                usingBlock:(void (__attribute__((noescape)) ^ _Nonnull)(KeyType _Nonnull key, ObjectType _Nonnull obj, BOOL * _Nonnull stop))block
    __attribute__((swift_private));
#endif

- (nonnull NSArray<KeyType> *)keysSortedByValueUsingSelector:(nonnull SEL)comparator;

@property (readonly, copy, nonnull) NSString *descriptionInStringsFileFormat;
- (nonnull NSString *)descriptionWithLocale:(nullable id)locale;
- (nonnull NSString *)descriptionWithLocale:(nullable id)locale indent:(NSUInteger)level;

@end

// Swift imports the class as itself: only NSDictionary is bridged to Dictionary.
OBJC_VISIBLE
@interface NSMutableDictionary<KeyType, ObjectType> : NSDictionary<KeyType, ObjectType>

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithCapacity:(NSUInteger)numItems NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithObjects:(const ObjectType _Nonnull [_Nullable])objects
                                forKeys:(const KeyType <NSCopying> _Nonnull [_Nullable])keys
                                  count:(NSUInteger)cnt NS_DESIGNATED_INITIALIZER;
- (nonnull instancetype)initWithSharedKeySet:(nonnull id)keyset;

- (void)setObject:(nonnull ObjectType)anObject forKey:(nonnull KeyType <NSCopying>)aKey;
- (void)removeObjectForKey:(nonnull KeyType)aKey;

- (void)setValue:(nullable ObjectType)value forKey:(nonnull NSString *)key;
- (void)setObject:(nullable ObjectType)obj forKeyedSubscript:(nonnull KeyType <NSCopying>)key;
- (void)addEntriesFromDictionary:(nonnull NSDictionary<KeyType, ObjectType> *)otherDictionary;
- (void)setDictionary:(nonnull NSDictionary<KeyType, ObjectType> *)otherDictionary;
- (void)removeAllObjects;
- (void)removeObjectsForKeys:(nonnull NSArray<KeyType> *)keyArray;

@end

#endif

#endif
