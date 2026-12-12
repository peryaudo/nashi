// SPDX-License-Identifier: Apache-2.0
// The error class as Objective-C declares it, from
// https://developer.apple.com/documentation/foundation/nserror and the pages of its members
// (docs/spec/Foundation/NSError.md, "What Nashi declares"). The class is an Objective-C class
// because the Swift runtime takes it for one: it makes the class of a bridged Swift error a
// subclass of it and casts an Error to it only as to an Objective-C class (swiftlang/swift,
// stdlib/public/runtime/ErrorObject.mm and DynamicCast.cpp). Its members that are written in
// Swift are in NSError.swift.
//
// - The members whose type is a dictionary, an array of errors or a block are declared in
//   Swift alone, since no class of Objective-C stands for those types here. The user info is
//   kept as one object, which the initializer and the property below hand over as it is; both
//   are for Foundation's own use and carry no name of the documentation.
// - The informal protocol of a recovery attempter,
//   https://developer.apple.com/documentation/foundation/nserrorrecoveryattempting: two methods
//   that the pages declare on the root class and that no class implements but the one a
//   recoverable error answers with (ErrorBridging.swift of ThirdParty/swift-overlay). They are declared and not implemented,
//   so that an object answers them only if its class does.
// - The reference type of Core Foundation's error,
//   https://developer.apple.com/documentation/corefoundation/cferror, which is the same object
//   as an NSError. The Swift runtime finds the conformance of an NSError to Error under this
//   type's name (ErrorObject.mm). It is declared here, as the reference alone and with no
//   function, until that module exists.

#ifndef _FOUNDATION_NSERROR_H_
#define _FOUNDATION_NSERROR_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSError : NSObject <NSCopying>

- (nonnull instancetype)initWithDomain:(nonnull NSString *)domain code:(NSInteger)code nashiUserInfo:(nullable id)userInfo
    NS_DESIGNATED_INITIALIZER __attribute__((swift_private));

@property (readonly, copy, nonnull) NSString *domain;
@property (readonly) NSInteger code;
@property (readonly, nonnull) id userInfo __attribute__((swift_private));

@property (readonly, copy, nonnull) NSString *localizedDescription;
@property (readonly, copy, nullable) NSString *localizedFailureReason;
@property (readonly, copy, nullable) NSString *localizedRecoverySuggestion;
@property (readonly, copy, nullable) NSArray<NSString *> *localizedRecoveryOptions;
@property (readonly, strong, nullable) id recoveryAttempter;
@property (readonly, copy, nullable) NSString *helpAnchor;

@end

typedef struct __attribute__((objc_bridge(NSError))) __CFError *CFErrorRef;

@interface NSObject (NSErrorRecoveryAttempting)

- (void)attemptRecoveryFromError:(nonnull NSError *)error optionIndex:(NSUInteger)recoveryOptionIndex delegate:(nullable id)delegate didRecoverSelector:(nullable SEL)didRecoverSelector contextInfo:(nullable void *)contextInfo
    __attribute__((swift_name("attemptRecovery(fromError:optionIndex:delegate:didRecoverSelector:contextInfo:)")));
- (BOOL)attemptRecoveryFromError:(nonnull NSError *)error optionIndex:(NSUInteger)recoveryOptionIndex;

@end

#endif

#endif
