// SPDX-License-Identifier: Apache-2.0
#ifndef _FOUNDATION_NSURLSESSIONENUMS_H_
#define _FOUNDATION_NSURLSESSIONENUMS_H_
#include <Foundation/NSObject.h>

#if defined(__OBJC__)
// The open enumerations preserve unnamed raw values (URLSession.md, U1).
#define NASHI_SESSION_ENUM(name) \
    typedef enum __attribute__((enum_extensibility(open), swift_private)) name : NSInteger name; \
    enum name : NSInteger

#define NASHI_SESSION_CASE(prefix, suffix, swiftCase, value) \
    prefix##suffix __attribute__((swift_name(#swiftCase))) = value

NASHI_SESSION_ENUM(NSURLSessionResponseDisposition) {
    NASHI_SESSION_CASE(NSURLSessionResponseDisposition, Cancel, cancel, 0),
    NASHI_SESSION_CASE(NSURLSessionResponseDisposition, Allow, allow, 1),
    NASHI_SESSION_CASE(NSURLSessionResponseDisposition, BecomeDownload, becomeDownload, 2),
    NASHI_SESSION_CASE(NSURLSessionResponseDisposition, BecomeStream, becomeStream, 3),
};

NASHI_SESSION_ENUM(NSURLSessionAuthChallengeDisposition) {
    NASHI_SESSION_CASE(NSURLSessionAuthChallengeDisposition, UseCredential, useCredential, 0),
    NASHI_SESSION_CASE(NSURLSessionAuthChallengeDisposition, PerformDefaultHandling, performDefaultHandling, 1),
    NASHI_SESSION_CASE(NSURLSessionAuthChallengeDisposition, CancelAuthenticationChallenge, cancelAuthenticationChallenge, 2),
    NASHI_SESSION_CASE(NSURLSessionAuthChallengeDisposition, RejectProtectionSpace, rejectProtectionSpace, 3),
};

NASHI_SESSION_ENUM(NSURLSessionDelayedRequestDisposition) {
    NASHI_SESSION_CASE(NSURLSessionDelayedRequestDisposition, ContinueLoading, continueLoading, 0),
    NASHI_SESSION_CASE(NSURLSessionDelayedRequestDisposition, UseNewRequest, useNewRequest, 1),
    NASHI_SESSION_CASE(NSURLSessionDelayedRequestDisposition, Cancel, cancel, 2),
};

NASHI_SESSION_ENUM(NSURLSessionTaskState) {
    NASHI_SESSION_CASE(NSURLSessionTaskState, Running, running, 0),
    NASHI_SESSION_CASE(NSURLSessionTaskState, Suspended, suspended, 1),
    NASHI_SESSION_CASE(NSURLSessionTaskState, Canceling, canceling, 2),
    NASHI_SESSION_CASE(NSURLSessionTaskState, Completed, completed, 3),
};

#undef NASHI_SESSION_CASE
#undef NASHI_SESSION_ENUM

#endif
#endif
