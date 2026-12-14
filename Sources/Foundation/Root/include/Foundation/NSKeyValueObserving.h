// SPDX-License-Identifier: Apache-2.0
// Key-value observing of the root class, declared from
// https://developer.apple.com/documentation/objectivec/nskeyvalueobserving and the pages of its
// members (docs/spec/Foundation/KVO.md).
//
// The integer values of the three enumerations below are not given by any page; they are
// unconfirmed until the probes of U1 in the memo record them.
//
// What Objective-C cannot express here is Swift's own (Sources/Foundation/Root/KeyValueObserving.swift):
// the members taking `IndexSet`, the constants of NSKeyValueChangeKey, NSKeyValueObservation,
// NSKeyValueObservedChange, NSKeyValueObservingCustomization and the key-path members.

#ifndef _FOUNDATION_NSKEYVALUEOBSERVING_H_
#define _FOUNDATION_NSKEYVALUEOBSERVING_H_

#include <Foundation/NSDictionary.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSSet.h>
#include <Foundation/NSString.h>

typedef enum __attribute__((enum_extensibility(open))) NSKeyValueChange : NSUInteger NSKeyValueChange;
enum NSKeyValueChange : NSUInteger {
    NSKeyValueChangeSetting __attribute__((swift_name("setting"))) = 1,
    NSKeyValueChangeInsertion __attribute__((swift_name("insertion"))) = 2,
    NSKeyValueChangeRemoval __attribute__((swift_name("removal"))) = 3,
    NSKeyValueChangeReplacement __attribute__((swift_name("replacement"))) = 4,
};

typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSKeyValueObservingOptions : NSUInteger NSKeyValueObservingOptions;
enum NSKeyValueObservingOptions : NSUInteger {
    NSKeyValueObservingOptionNew __attribute__((swift_name("new"))) = (1UL << 0),
    NSKeyValueObservingOptionOld __attribute__((swift_name("old"))) = (1UL << 1),
    NSKeyValueObservingOptionInitial __attribute__((swift_name("initial"))) = (1UL << 2),
    NSKeyValueObservingOptionPrior __attribute__((swift_name("prior"))) = (1UL << 3),
};

typedef enum __attribute__((enum_extensibility(open))) NSKeyValueSetMutationKind : NSUInteger NSKeyValueSetMutationKind;
enum NSKeyValueSetMutationKind : NSUInteger {
    NSKeyValueUnionSetMutation __attribute__((swift_name("union"))) = 1,
    NSKeyValueMinusSetMutation __attribute__((swift_name("minus"))) = 2,
    NSKeyValueIntersectSetMutation __attribute__((swift_name("intersect"))) = 3,
    NSKeyValueSetSetMutation __attribute__((swift_name("set"))) = 4,
};

typedef NSString *NSKeyValueChangeKey __attribute__((swift_newtype(enum)));

#if defined(__OBJC__)

@interface NSObject (NSKeyValueObserving)

- (void)observeValueForKeyPath:(nullable NSString *)keyPath
                      ofObject:(nullable id)object
                        change:(nullable NSDictionary<NSKeyValueChangeKey, id> *)change
                       context:(nullable void *)context;

@end

@interface NSObject (NSKeyValueObserverRegistration)

- (void)addObserver:(nonnull NSObject *)observer
         forKeyPath:(nonnull NSString *)keyPath
            options:(NSKeyValueObservingOptions)options
            context:(nullable void *)context;
- (void)removeObserver:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath context:(nullable void *)context;
- (void)removeObserver:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath;

@end

@interface NSObject (NSKeyValueObserverNotification)

- (void)willChangeValueForKey:(nonnull NSString *)key;
- (void)didChangeValueForKey:(nonnull NSString *)key;
- (void)willChangeValueForKey:(nonnull NSString *)key
              withSetMutation:(NSKeyValueSetMutationKind)mutationKind
                 usingObjects:(nonnull NSSet *)objects
    __attribute__((swift_name("willChangeValue(forKey:withSetMutation:using:)")));
- (void)didChangeValueForKey:(nonnull NSString *)key
             withSetMutation:(NSKeyValueSetMutationKind)mutationKind
                usingObjects:(nonnull NSSet *)objects
    __attribute__((swift_name("didChangeValue(forKey:withSetMutation:using:)")));

@end

@interface NSObject (NSKeyValueObservingCustomization)

+ (nonnull NSSet<NSString *> *)keyPathsForValuesAffectingValueForKey:(nonnull NSString *)key;
+ (BOOL)automaticallyNotifiesObserversForKey:(nonnull NSString *)key;

@property (nullable) void *observationInfo;

@end

#endif

#endif
