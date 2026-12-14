// SPDX-License-Identifier: Apache-2.0
// Root key-value observing (docs/spec/Foundation/KVO.md). Declared, not implemented yet.

#import <Foundation/NSKeyValueObserving.h>
#import "NashiUnimplemented.h"

@implementation NSObject (NSKeyValueObserving)

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey, id> *)change context:(void *)context {
    NASHI_UNIMPLEMENTED("NSObject.observeValue(forKeyPath:of:change:context:)");
}

@end

@implementation NSObject (NSKeyValueObserverRegistration)

- (void)addObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void *)context {
    NASHI_UNIMPLEMENTED("NSObject.addObserver(_:forKeyPath:options:context:)");
}

- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath context:(void *)context {
    NASHI_UNIMPLEMENTED("NSObject.removeObserver(_:forKeyPath:context:)");
}

- (void)removeObserver:(NSObject *)observer forKeyPath:(NSString *)keyPath {
    NASHI_UNIMPLEMENTED("NSObject.removeObserver(_:forKeyPath:)");
}

@end

@implementation NSObject (NSKeyValueObserverNotification)

- (void)willChangeValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.willChangeValue(forKey:)");
}

- (void)didChangeValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.didChangeValue(forKey:)");
}

- (void)willChangeValueForKey:(NSString *)key withSetMutation:(NSKeyValueSetMutationKind)mutationKind usingObjects:(NSSet *)objects {
    NASHI_UNIMPLEMENTED("NSObject.willChangeValue(forKey:withSetMutation:using:)");
}

- (void)didChangeValueForKey:(NSString *)key withSetMutation:(NSKeyValueSetMutationKind)mutationKind usingObjects:(NSSet *)objects {
    NASHI_UNIMPLEMENTED("NSObject.didChangeValue(forKey:withSetMutation:using:)");
}

@end

@implementation NSObject (NSKeyValueObservingCustomization)

+ (NSSet<NSString *> *)keyPathsForValuesAffectingValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.keyPathsForValuesAffectingValue(forKey:)");
}

+ (BOOL)automaticallyNotifiesObserversForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.automaticallyNotifiesObservers(forKey:)");
}

- (void *)observationInfo {
    NASHI_UNIMPLEMENTED("NSObject.observationInfo");
}

- (void)setObservationInfo:(void *)observationInfo {
    NASHI_UNIMPLEMENTED("NSObject.observationInfo");
}

@end
