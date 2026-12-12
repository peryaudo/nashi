// SPDX-License-Identifier: Apache-2.0
// What the notification classes need of Objective-C's side
// (docs/spec/Foundation/NotificationCenter.md): the type of a notification's name,
// https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct, a string
// type that Swift sees as a structure around its raw value. The classes NSNotification and
// NSNotificationCenter themselves are written in Swift (NSNotification.swift,
// NotificationCenter.swift), where `NSNotification.Name` names this type.

#ifndef _FOUNDATION_NSNOTIFICATION_H_
#define _FOUNDATION_NSNOTIFICATION_H_

#include <Foundation/NSString.h>

#if defined(__OBJC__)

typedef NSString *NSNotificationName __attribute__((swift_newtype(struct))) __attribute__((swift_private));

#endif

#endif
