// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Errors: each function sends one message.

#import "Helpers.h"
#import <objc/runtime.h>

NSString *ErrorsDomain(id error) {
    return [(NSError *)error domain];
}

long ErrorsCode(id error) {
    return [(NSError *)error code];
}

id ErrorsUserInfo(id error) {
    return [(NSError *)error userInfo];
}

NSString *ErrorsLocalizedDescription(id error) {
    return [(NSError *)error localizedDescription];
}

NSString *ErrorsLocalizedFailureReason(id error) {
    return [(NSError *)error localizedFailureReason];
}

NSString *ErrorsLocalizedRecoverySuggestion(id error) {
    return [(NSError *)error localizedRecoverySuggestion];
}

NSArray *ErrorsLocalizedRecoveryOptions(id error) {
    return [(NSError *)error localizedRecoveryOptions];
}

id ErrorsRecoveryAttempter(id error) {
    return [(NSError *)error recoveryAttempter];
}

NSString *ErrorsHelpAnchor(id error) {
    return [(NSError *)error helpAnchor];
}

NSString *ErrorsDescription(id error) {
    return [(NSError *)error description];
}

NSString *ErrorsDebugDescription(id error) {
    return [(NSError *)error debugDescription];
}

id ErrorsCopy(id error) {
    return [(NSError *)error copyWithZone:NULL];
}

BOOL ErrorsIsEqual(id error, id other) {
    return [(NSError *)error isEqual:other];
}

unsigned long ErrorsHash(id error) {
    return [(NSError *)error hash];
}

BOOL ErrorsResponds(id object, const char *selector) {
    return [object respondsToSelector:sel_registerName(selector)];
}

BOOL ErrorsAttempt(id attempter, id error, unsigned long index) {
    return [attempter attemptRecoveryFromError:error optionIndex:index];
}

@implementation ErrorsDelegate

- (void)didRecover:(BOOL)recovered contextInfo:(void *)context {
    _calls += 1;
    _recovered = recovered;
    _context = context;
}

@end

void ErrorsAttemptWithDelegate(id attempter, id error, unsigned long index, ErrorsDelegate *delegate, BOOL named, void *context) {
    [attempter attemptRecoveryFromError:error optionIndex:index delegate:delegate
                     didRecoverSelector:(named ? @selector(didRecover:contextInfo:) : NULL) contextInfo:context];
}
