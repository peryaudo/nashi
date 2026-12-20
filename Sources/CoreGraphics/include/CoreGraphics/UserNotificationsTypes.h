// SPDX-License-Identifier: Apache-2.0

#ifndef NASHI_USER_NOTIFICATIONS_TYPES_H
#define NASHI_USER_NOTIFICATIONS_TYPES_H

#include <objc/NSObjCRuntime.h>

// Open integer domain: docs/spec/UserNotifications/Center.md Q8.
typedef enum __attribute__((enum_extensibility(open))) UNAuthorizationStatus : NSInteger {
    UNAuthorizationStatusNotDetermined = 0,
    UNAuthorizationStatusDenied = 1,
    UNAuthorizationStatusAuthorized = 2,
    UNAuthorizationStatusProvisional = 3,
    UNAuthorizationStatusEphemeral = 4
} UNAuthorizationStatus;

#endif
