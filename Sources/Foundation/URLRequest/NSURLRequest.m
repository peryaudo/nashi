// SPDX-License-Identifier: Apache-2.0

#import <Foundation/NSURLRequest.h>

extern id _NashiCreateRequestState(NSURL *url, NSUInteger policy, double timeout);
extern id _NashiCopyRequestState(NSURLRequest *request);
extern id _NashiDecodeRequestState(NSCoder *coder);
extern NSString *_NashiRequestMethod(NSURLRequest *request);
extern void _NashiSetRequestMethod(NSURLRequest *request, NSString *method);
extern _Bool _NashiRequestsMatch(NSURLRequest *lhs, NSURLRequest *rhs);
extern NSUInteger _NashiRequestHash(NSURLRequest *request);
extern NSString *_NashiRequestDescription(NSURLRequest *request);

@implementation NSURLRequest

- (instancetype)init {
    return [self initWithRequestState:_NashiCreateRequestState(nil, NSURLRequestUseProtocolCachePolicy, 60)];
}

- (instancetype)initWithURL:(NSURL *)URL {
    return [self initWithURL:URL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:60];
}

- (instancetype)initWithURL:(NSURL *)URL cachePolicy:(NSURLRequestCachePolicy)policy timeoutInterval:(double)timeout {
    self = [super init];
    if (self) _requestState = [_NashiCreateRequestState(URL, policy, timeout) retain];
    return self;
}

- (instancetype)initWithRequestState:(id)state {
    self = [super init];
    if (self) _requestState = [state retain];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _requestState = [_NashiDecodeRequestState(coder) retain];
        if (!_requestState) {
            [self release];
            return nil;
        }
    }
    return self;
}

- (void)dealloc {
    [_requestState release];
    [super dealloc];
}

- (id)nashiRequestState {
    return _requestState;
}

- (NSString *)HTTPMethod {
    return _NashiRequestMethod(self);
}

- (BOOL)isEqual:(id)object {
    return self == object || ([object isKindOfClass:[NSURLRequest class]] && _NashiRequestsMatch(self, object));
}

- (NSUInteger)hash {
    return _NashiRequestHash(self);
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

- (id)mutableCopyWithZone:(NSZone *)zone {
    return [[NSMutableURLRequest allocWithZone:zone] initWithRequestState:_NashiCopyRequestState(self)];
}

- (NSString *)description {
    return _NashiRequestDescription(self);
}

- (NSString *)debugDescription {
    return _NashiRequestDescription(self);
}

@end

@implementation NSMutableURLRequest

- (NSString *)HTTPMethod {
    return [super HTTPMethod];
}

- (void)setHTTPMethod:(NSString *)method {
    _NashiSetRequestMethod(self, method);
}

- (id)copyWithZone:(NSZone *)zone {
    return [self mutableCopyWithZone:zone];
}

@end
