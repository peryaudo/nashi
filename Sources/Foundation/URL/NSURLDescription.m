// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurl
// See docs/spec/Foundation/NSURL.md.

#import <Foundation/NSURL.h>

extern id _NashiURLStringStorage(NSString *string, NSURL *base);
extern id _NashiURLDecodedStorage(NSCoder *coder);
extern NSString *_NashiURLDescription(NSURL *url);
extern _Bool _NashiURLsEqual(NSURL *lhs, NSURL *rhs);
extern NSUInteger _NashiURLHash(NSURL *url);

@implementation NSURL

- (instancetype)init {
    NSString *empty = [[NSString alloc] init];
    self = [self initWithString:empty relativeToURL:nil];
    [empty release];
    return self;
}

- (instancetype)initWithString:(NSString *)string relativeToURL:(NSURL *)base {
    self = [super init];
    if (self) {
        _urlStorage = [_NashiURLStringStorage(string, base) retain];
        if (!_urlStorage) {
            [self release];
            return nil;
        }
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _urlStorage = [_NashiURLDecodedStorage(coder) retain];
        if (!_urlStorage) {
            [self release];
            return nil;
        }
    }
    return self;
}

- (instancetype)initWithNashiURLStorage:(id)storage {
    self = [super init];
    if (self) _urlStorage = [storage retain];
    return self;
}

- (void)dealloc {
    [_urlStorage release];
    [super dealloc];
}

- (id)nashiURLStorage {
    return _urlStorage;
}

- (NSString *)description {
    return _NashiURLDescription(self);
}

- (NSString *)debugDescription {
    return _NashiURLDescription(self);
}

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:[NSURL class]] && _NashiURLsEqual(self, object);
}

- (NSUInteger)hash {
    return _NashiURLHash(self);
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

@end
