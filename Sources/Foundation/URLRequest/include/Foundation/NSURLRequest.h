// SPDX-License-Identifier: Apache-2.0
// The heads of the URL request classes, declared from
// https://developer.apple.com/documentation/foundation/nsurlrequest and
// https://developer.apple.com/documentation/foundation/nsmutableurlrequest
// (docs/spec/Foundation/URLRequest.md, "Declarations"). The method is declared here because
// the immutable class gives it as optional and the mutable class as nonoptional, which Swift
// accepts only from an imported property. The other members are in NSURLRequestMembers.swift.

#ifndef _FOUNDATION_NSURLREQUEST_H_
#define _FOUNDATION_NSURLREQUEST_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>
#include <Foundation/NSCoder.h>

#if defined(__OBJC__)

OBJC_VISIBLE
@interface NSURLRequest : NSObject <NSCopying, NSMutableCopying>

- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder;

@property (nullable, readonly, copy) NSString *HTTPMethod __attribute__((swift_name("httpMethod")));

@end

OBJC_VISIBLE
@interface NSMutableURLRequest : NSURLRequest

@property (nonnull, copy) NSString *HTTPMethod __attribute__((swift_name("httpMethod")));

@end

#endif

#endif
