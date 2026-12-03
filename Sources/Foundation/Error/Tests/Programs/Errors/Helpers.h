// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Errors, as main.swift sees it: functions that send an
// error the message of one selector (send.m), so that the selectors are checked and not only
// the Swift names, and a delegate for the recovery attempter's second method.

#import <Foundation/Foundation.h>

NSString *_Nullable ErrorsDomain(id _Nonnull error);
long ErrorsCode(id _Nonnull error);
id _Nullable ErrorsUserInfo(id _Nonnull error);
NSString *_Nonnull ErrorsLocalizedDescription(id _Nonnull error);
NSString *_Nullable ErrorsLocalizedFailureReason(id _Nonnull error);
NSString *_Nullable ErrorsLocalizedRecoverySuggestion(id _Nonnull error);
NSArray *_Nullable ErrorsLocalizedRecoveryOptions(id _Nonnull error);
id _Nullable ErrorsRecoveryAttempter(id _Nonnull error);
NSString *_Nullable ErrorsHelpAnchor(id _Nonnull error);
NSString *_Nonnull ErrorsDescription(id _Nonnull error);
NSString *_Nonnull ErrorsDebugDescription(id _Nonnull error);
id _Nonnull ErrorsCopy(id _Nonnull error);
BOOL ErrorsIsEqual(id _Nonnull error, id _Nullable other);
unsigned long ErrorsHash(id _Nonnull error);
BOOL ErrorsResponds(id _Nonnull object, const char *_Nonnull selector);
BOOL ErrorsAttempt(id _Nonnull attempter, id _Nonnull error, unsigned long index);

/// Records what the recovery attempter tells it.
@interface ErrorsDelegate : NSObject
@property (readonly) long calls;
@property (readonly) BOOL recovered;
@property (readonly, nullable) void *context;
@end

/// Sends the attempter the message with a delegate; the selector is that of the delegate's
/// recording method, or none when `named` is false.
void ErrorsAttemptWithDelegate(id _Nonnull attempter, id _Nonnull error, unsigned long index, ErrorsDelegate *_Nullable delegate, BOOL named, void *_Nullable context);
