// SPDX-License-Identifier: Apache-2.0

// The codes of DCError: a C enumeration, so that Swift keeps a number no case has
// (docs/spec/DeviceCheck/AppAttest.md, "Oracle answers").
#ifndef NASHI_DEVICE_CHECK_TYPES_H
#define NASHI_DEVICE_CHECK_TYPES_H

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open))) DCErrorCode : NSInteger {
    DCErrorCodeUnknownSystemFailure = 0,
    DCErrorCodeFeatureUnsupported = 1,
    DCErrorCodeInvalidInput = 2,
    DCErrorCodeInvalidKey = 3,
    DCErrorCodeServerUnavailable = 4
} DCErrorCode;

#endif
