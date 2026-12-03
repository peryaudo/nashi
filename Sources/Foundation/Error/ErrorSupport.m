// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the error class (NSError.h): the storage, whose four words after
// the object's first are laid out as the Swift runtime states them for the class of a bridged
// error, which it makes a subclass of this one (swiftlang/swift,
// stdlib/public/runtime/ErrorObject.mm: a reserved word, the code, the domain, the user info),
// and one method for each member, which asks the Swift half (NSError.swift) for the answer.

#import <Foundation/NSError.h>
#import <stdbool.h>

extern id _NashiErrorEmptyUserInfo(void);
extern NSString *_NashiErrorDescription(NSError *error);
extern NSString *_NashiErrorLocalizedDescription(NSError *error);
extern NSString *_NashiErrorLocalizedFailureReason(NSError *error);
extern NSString *_NashiErrorLocalizedRecoverySuggestion(NSError *error);
extern NSArray *_NashiErrorLocalizedRecoveryOptions(NSError *error);
extern id _NashiErrorRecoveryAttempter(NSError *error);
extern NSString *_NashiErrorHelpAnchor(NSError *error);
extern bool _NashiErrorIsEqual(NSError *error, id other);
extern NSUInteger _NashiErrorHash(NSError *error);

@implementation NSError {
    void *_reserved;
    NSInteger _code;
    NSString *_domain;
    id _userInfo;
}

- (instancetype)initWithDomain:(NSString *)domain code:(NSInteger)code nashiUserInfo:(id)userInfo {
    self = [super init];
    if (self != nil) {
        _code = code;
        _domain = [domain copyWithZone:NULL];
        _userInfo = [(userInfo != nil ? userInfo : _NashiErrorEmptyUserInfo()) retain];
    }
    return self;
}

// An error made without a domain has none: `domain` answers nil.
- (instancetype)init {
    NSString *none = nil;
    return [self initWithDomain:none code:0 nashiUserInfo:nil];
}

- (void)dealloc {
    [_domain release];
    [_userInfo release];
    [super dealloc];
}

- (NSString *)domain {
    return _domain;
}

- (NSInteger)code {
    return _code;
}

- (id)userInfo {
    return _userInfo;
}

- (NSString *)localizedDescription {
    return _NashiErrorLocalizedDescription(self);
}

- (NSString *)localizedFailureReason {
    return _NashiErrorLocalizedFailureReason(self);
}

- (NSString *)localizedRecoverySuggestion {
    return _NashiErrorLocalizedRecoverySuggestion(self);
}

- (NSArray<NSString *> *)localizedRecoveryOptions {
    return _NashiErrorLocalizedRecoveryOptions(self);
}

- (id)recoveryAttempter {
    return _NashiErrorRecoveryAttempter(self);
}

- (NSString *)helpAnchor {
    return _NashiErrorHelpAnchor(self);
}

- (NSString *)description {
    return _NashiErrorDescription(self);
}

// Another error with the same domain, code and user info.
- (id)copyWithZone:(NSZone *)zone {
    return [[NSError allocWithZone:zone] initWithDomain:[self domain] code:[self code] nashiUserInfo:[self userInfo]];
}

- (BOOL)isEqual:(id)object {
    return _NashiErrorIsEqual(self, object) ? YES : NO;
}

- (NSUInteger)hash {
    return _NashiErrorHash(self);
}

@end

// Whether the error has a domain: one made by `init` has none.
int _NashiErrorHasDomain(NSError *error) {
    return [error domain] != nil;
}
