// SPDX-License-Identifier: Apache-2.0
// The members NSURLRequest.h declares (docs/spec/Foundation/URLRequest.md, "Declarations").

#import <Foundation/NSURLRequest.h>
#import "../Root/NashiUnimplemented.h"

@implementation NSURLRequest

- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder {
    NASHI_UNIMPLEMENTED("NSURLRequest.init(coder:)");
}

- (nullable NSString *)HTTPMethod {
    NASHI_UNIMPLEMENTED("NSURLRequest.httpMethod");
}

- (BOOL)isEqual:(nullable id)object {
    NASHI_UNIMPLEMENTED("NSURLRequest.isEqual(_:)");
}

- (NSUInteger)hash {
    NASHI_UNIMPLEMENTED("NSURLRequest.hash");
}

- (nonnull id)copyWithZone:(nullable NSZone *)zone {
    NASHI_UNIMPLEMENTED("NSURLRequest.copy(with:)");
}

- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone {
    NASHI_UNIMPLEMENTED("NSURLRequest.mutableCopy(with:)");
}

@end

@implementation NSMutableURLRequest

- (nonnull NSString *)HTTPMethod {
    NASHI_UNIMPLEMENTED("NSMutableURLRequest.httpMethod");
}

- (void)setHTTPMethod:(nonnull NSString *)method {
    NASHI_UNIMPLEMENTED("NSMutableURLRequest.httpMethod");
}

@end
