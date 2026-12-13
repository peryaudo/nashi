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
#include <Foundation/NSURL.h>

#if defined(__OBJC__)

#define NASHI_REQUEST_ENUM(name, swiftName) \
    typedef enum __attribute__((enum_extensibility(open), swift_name(swiftName))) name : NSUInteger name; \
    enum name : NSUInteger

NASHI_REQUEST_ENUM(NSURLRequestCachePolicy, "NSURLRequest.CachePolicy") {
    NSURLRequestUseProtocolCachePolicy = 0,
    NSURLRequestReloadIgnoringLocalCacheData = 1,
    NSURLRequestReturnCacheDataElseLoad = 2,
    NSURLRequestReturnCacheDataDontLoad = 3,
    NSURLRequestReloadIgnoringLocalAndRemoteCacheData = 4,
    NSURLRequestReloadRevalidatingCacheData = 5,
};

NASHI_REQUEST_ENUM(NSURLRequestNetworkServiceType, "NSURLRequest.NetworkServiceType") {
    NSURLRequestNetworkServiceTypeDefault = 0,
    NSURLRequestNetworkServiceTypeVoip = 1,
    NSURLRequestNetworkServiceTypeVideo = 2,
    NSURLRequestNetworkServiceTypeBackground = 3,
    NSURLRequestNetworkServiceTypeVoice = 4,
    NSURLRequestNetworkServiceTypeResponsiveData = 6,
    NSURLRequestNetworkServiceTypeAvStreaming = 8,
    NSURLRequestNetworkServiceTypeResponsiveAV = 9,
    NSURLRequestNetworkServiceTypeCallSignaling = 11,
};

NASHI_REQUEST_ENUM(NSURLRequestAttribution, "NSURLRequest.Attribution") {
    NSURLRequestAttributionDeveloper = 0,
    NSURLRequestAttributionUser = 1,
};

#undef NASHI_REQUEST_ENUM

OBJC_VISIBLE
@interface NSURLRequest : NSObject <NSCopying, NSMutableCopying> {
@private
    id _requestState;
}

- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL
    __attribute__((swift_name("init(url:)")));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL cachePolicy:(NSURLRequestCachePolicy)policy timeoutInterval:(double)timeout
    __attribute__((swift_name("init(url:cachePolicy:timeoutInterval:)"), objc_designated_initializer));
- (nonnull instancetype)initWithRequestState:(nonnull id)state
    __attribute__((swift_private, objc_designated_initializer));
- (nonnull id)nashiRequestState __attribute__((swift_private));

- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer, swift_attr("required")));

@property (nullable, readonly, copy) NSString *HTTPMethod __attribute__((swift_name("httpMethod")));

@end

OBJC_VISIBLE
@interface NSMutableURLRequest : NSURLRequest

@property (nonnull, copy) NSString *HTTPMethod __attribute__((swift_name("httpMethod")));

@end

#endif

#endif
