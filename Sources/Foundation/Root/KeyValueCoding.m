// SPDX-License-Identifier: Apache-2.0
// The key-value coding members of the root class (docs/spec/Foundation/KVC.md); declared, not yet
// implemented.

#import <Foundation/NSKeyValueCoding.h>
#import "NashiUnimplemented.h"

@implementation NSObject (NSKeyValueCoding)

+ (BOOL)accessInstanceVariablesDirectly {
    NASHI_UNIMPLEMENTED("NSObject.accessInstanceVariablesDirectly");
}

- (id)valueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.value(forKey:)");
}

- (void)setValue:(id)value forKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.setValue(_:forKey:)");
}

- (BOOL)validateValue:(id *)ioValue forKey:(NSString *)inKey error:(NSError **)outError {
    NASHI_UNIMPLEMENTED("NSObject.validateValue(_:forKey:)");
}

- (NSMutableArray *)mutableArrayValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.mutableArrayValue(forKey:)");
}

- (NSMutableSet *)mutableSetValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.mutableSetValue(forKey:)");
}

- (id)valueForKeyPath:(NSString *)keyPath {
    NASHI_UNIMPLEMENTED("NSObject.value(forKeyPath:)");
}

- (void)setValue:(id)value forKeyPath:(NSString *)keyPath {
    NASHI_UNIMPLEMENTED("NSObject.setValue(_:forKeyPath:)");
}

- (BOOL)validateValue:(id *)ioValue forKeyPath:(NSString *)inKeyPath error:(NSError **)outError {
    NASHI_UNIMPLEMENTED("NSObject.validateValue(_:forKeyPath:)");
}

- (NSMutableArray *)mutableArrayValueForKeyPath:(NSString *)keyPath {
    NASHI_UNIMPLEMENTED("NSObject.mutableArrayValue(forKeyPath:)");
}

- (NSMutableSet *)mutableSetValueForKeyPath:(NSString *)keyPath {
    NASHI_UNIMPLEMENTED("NSObject.mutableSetValue(forKeyPath:)");
}

- (id)valueForUndefinedKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.value(forUndefinedKey:)");
}

- (void)setValue:(id)value forUndefinedKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.setValue(_:forUndefinedKey:)");
}

- (void)setNilValueForKey:(NSString *)key {
    NASHI_UNIMPLEMENTED("NSObject.setNilValueForKey(_:)");
}

- (NSDictionary *)dictionaryWithValuesForKeys:(NSArray *)keys {
    NASHI_UNIMPLEMENTED("NSObject.dictionaryWithValues(forKeys:)");
}

- (void)setValuesForKeysWithDictionary:(NSDictionary *)keyedValues {
    NASHI_UNIMPLEMENTED("NSObject.setValuesForKeys(_:)");
}

@end
