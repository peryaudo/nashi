// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurl
// See docs/spec/Foundation/NSURL.md. The bridge gives imported methods
// that take NSURL the Swift parameter type URL.

#ifndef _FOUNDATION_NSURL_H_
#define _FOUNDATION_NSURL_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>
#include <Foundation/NSCoder.h>

#if defined(__OBJC__)

OBJC_VISIBLE
__attribute__((swift_bridge("FoundationEssentials.URL")))
@interface NSURL : NSObject <NSCopying> {
@private
    id _urlStorage;
}

- (nonnull instancetype)init;
- (nullable instancetype)initWithString:(nonnull NSString *)string relativeToURL:(nullable NSURL *)base
    __attribute__((swift_name("init(string:relativeTo:)"), objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder
    __attribute__((objc_designated_initializer, swift_attr("required")));
- (nonnull instancetype)initWithNashiURLStorage:(nonnull id)storage
    __attribute__((swift_private, objc_designated_initializer));
- (nonnull id)nashiURLStorage __attribute__((swift_private));

@end

#endif

#endif
