// SPDX-License-Identifier: Apache-2.0
// What the thread, operation and queue classes need of Objective-C's side
// (docs/spec/Foundation/Threading.md): the two enumerations of the area, declared from
// https://developer.apple.com/documentation/foundation/qualityofservice and
// https://developer.apple.com/documentation/foundation/operation/queuepriority-swift.enum, whose
// Objective-C sides give them as enumerations of NSInteger named NSQualityOfService and
// NSOperationQueuePriority. Swift imports each as an enumeration that keeps a raw value that is
// no case's, which is what the oracle recorded of `init(rawValue:)` (E2). No page gives a raw
// value; they are those the oracle recorded (E1: `e1_qos_raw_values`,
// `e1_queuepriority_raw_values`).
//
// The classes themselves are written in Swift (Sources/Foundation/Threading/), and a C header
// cannot place a type inside a Swift class: the priority has a private Swift spelling here, and
// `Operation.QueuePriority` names it in Operation.swift.

#ifndef _FOUNDATION_NSOPERATION_H_
#define _FOUNDATION_NSOPERATION_H_

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_name("QualityOfService"))) NSQualityOfService : NSInteger NSQualityOfService;
enum NSQualityOfService : NSInteger {
    NSQualityOfServiceUserInteractive = 33,
    NSQualityOfServiceUserInitiated = 25,
    NSQualityOfServiceUtility = 17,
    NSQualityOfServiceBackground = 9,
    NSQualityOfServiceDefault = -1,
};

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSOperationQueuePriority : NSInteger NSOperationQueuePriority;
enum NSOperationQueuePriority : NSInteger {
    NSOperationQueuePriorityVeryLow = -8,
    NSOperationQueuePriorityLow = -4,
    NSOperationQueuePriorityNormal = 0,
    NSOperationQueuePriorityHigh = 4,
    NSOperationQueuePriorityVeryHigh = 8,
};

#endif
