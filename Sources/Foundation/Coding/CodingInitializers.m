// SPDX-License-Identifier: Apache-2.0
// Required initializers of imported classes (NSCoding.md R1, R2, R6, R11).
#import <Foundation/NSCoder.h>

extern NSString *_NashiDecodeString(NSCoder *);
extern NSError *_NashiDecodeError(NSCoder *);
extern NSArray *_NashiDecodeArray(NSCoder *);
extern NSArray *_NashiDecodeKeyedMembers(NSCoder *);
extern NSDictionary *_NashiDecodeDictionary(NSCoder *);
extern _Bool _NashiDecodeCountedSet(NSCoder *, NSCountedSet *);

@implementation NSString (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *value = _NashiDecodeString(coder);
    if (value) return [self initWithString:value];
    [self release];
    return nil;
}
@end

@implementation NSError (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSError *value = _NashiDecodeError(coder);
    if (value) return [self initWithDomain:value.domain code:value.code nashiUserInfo:value.userInfo];
    [self release];
    return nil;
}
@end

@implementation NSArray (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSArray *values = _NashiDecodeArray(coder);
    if (values) return [self initWithArray:values];
    [self release];
    return nil;
}
@end

@implementation NSDictionary (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSDictionary *values = _NashiDecodeDictionary(coder);
    if (values) return [self initWithDictionary:values];
    [self release];
    return nil;
}
@end

@implementation NSSet (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ([self isKindOfClass:[NSCountedSet class]]) {
        self = [self init];
        if (self && _NashiDecodeCountedSet(coder, (NSCountedSet *)self)) return self;
    } else {
        NSArray *members = _NashiDecodeKeyedMembers(coder);
        if (members) return [self initWithArray:members];
    }
    [self release];
    return nil;
}
@end

@implementation NSNull (NSCoding)
- (instancetype)initWithCoder:(NSCoder *)coder {
    // NSSet.md D46, R6. Allocation already returned the singleton.
    return [self init];
}
@end
