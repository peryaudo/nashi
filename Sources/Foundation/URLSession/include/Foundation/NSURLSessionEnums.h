// SPDX-License-Identifier: Apache-2.0
#ifndef _FOUNDATION_NSURLSESSIONENUMS_H_
#define _FOUNDATION_NSURLSESSIONENUMS_H_
#include <Foundation/NSObject.h>

#if defined(__OBJC__)
// The open enumerations preserve unnamed raw values (URLSession.md, U1).
typedef enum __attribute__((enum_extensibility(open), swift_private)) NSURLSessionResponseDisposition : NSInteger NSURLSessionResponseDisposition;
enum NSURLSessionResponseDisposition : NSInteger {
    NSURLSessionResponseDispositionCancel __attribute__((swift_name("cancel"))) = 0,
    NSURLSessionResponseDispositionAllow __attribute__((swift_name("allow"))) = 1,
    NSURLSessionResponseDispositionBecomeDownload __attribute__((swift_name("becomeDownload"))) = 2,
    NSURLSessionResponseDispositionBecomeStream __attribute__((swift_name("becomeStream"))) = 3,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSURLSessionAuthChallengeDisposition : NSInteger NSURLSessionAuthChallengeDisposition;
enum NSURLSessionAuthChallengeDisposition : NSInteger {
    NSURLSessionAuthChallengeDispositionUseCredential __attribute__((swift_name("useCredential"))) = 0,
    NSURLSessionAuthChallengeDispositionPerformDefaultHandling __attribute__((swift_name("performDefaultHandling"))) = 1,
    NSURLSessionAuthChallengeDispositionCancelAuthenticationChallenge __attribute__((swift_name("cancelAuthenticationChallenge"))) = 2,
    NSURLSessionAuthChallengeDispositionRejectProtectionSpace __attribute__((swift_name("rejectProtectionSpace"))) = 3,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSURLSessionDelayedRequestDisposition : NSInteger NSURLSessionDelayedRequestDisposition;
enum NSURLSessionDelayedRequestDisposition : NSInteger {
    NSURLSessionDelayedRequestDispositionContinueLoading __attribute__((swift_name("continueLoading"))) = 0,
    NSURLSessionDelayedRequestDispositionUseNewRequest __attribute__((swift_name("useNewRequest"))) = 1,
    NSURLSessionDelayedRequestDispositionCancel __attribute__((swift_name("cancel"))) = 2,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSURLSessionTaskState : NSInteger NSURLSessionTaskState;
enum NSURLSessionTaskState : NSInteger {
    NSURLSessionTaskStateRunning __attribute__((swift_name("running"))) = 0,
    NSURLSessionTaskStateSuspended __attribute__((swift_name("suspended"))) = 1,
    NSURLSessionTaskStateCanceling __attribute__((swift_name("canceling"))) = 2,
    NSURLSessionTaskStateCompleted __attribute__((swift_name("completed"))) = 3,
};

#endif
#endif
