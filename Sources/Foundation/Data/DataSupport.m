// SPDX-License-Identifier: Apache-2.0
// The methods that print a data object. The class is written in Swift (NSData.swift). Swift's
// own `description` of the root class sends the Objective-C message and cannot be overridden
// from Swift, so the methods are added here and their texts are made in Swift (DataText.swift).
// NSMutableData is implemented here over the functions of NSData.swift.

#import <Foundation/NSData.h>
#import <Foundation/NSString.h>
#import "../Root/NashiUnimplemented.h"

#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

extern NSString *_NashiDataDescription(NSData *data);
extern NSString *_NashiDataDebugDescription(NSData *data);

extern void _NashiDataSetUp(NSData *data);
extern _Bool _NashiDataDecode(NSData *data, NSCoder *coder);

@implementation NSData (NashiDescription)

- (instancetype)init {
    self = [super init];
    if (self) {
        _NashiDataSetUp(self);
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self init];
    if (self && !_NashiDataDecode(self, coder)) {
        [self release];
        return nil;
    }
    return self;
}

- (NSString *)description {
    return _NashiDataDescription(self);
}

- (NSString *)debugDescription {
    return _NashiDataDebugDescription(self);
}

@end

extern void _NashiDataReserveHint(NSMutableData *data, NSInteger capacity);
extern _Bool _NashiDataZeroFill(NSMutableData *data, NSInteger length);
extern void _NashiDataSetLength(NSMutableData *data, NSInteger length);
extern void *_NashiDataMutableBytes(NSMutableData *data);
extern void _NashiDataAppend(NSMutableData *data, const void *bytes, NSInteger length);
extern void _NashiDataAppendData(NSMutableData *data, NSData *other);
extern void _NashiDataIncreaseLength(NSMutableData *data, NSInteger extraLength);
extern void _NashiDataReplaceRange(NSMutableData *data, NSInteger location, NSInteger length, const void *bytes);
extern void _NashiDataReplaceRangeWithLength(NSMutableData *data, NSInteger location, NSInteger length,
                                             const void *bytes, NSInteger count);
extern void _NashiDataResetRange(NSMutableData *data, NSInteger location, NSInteger length);
extern void _NashiDataSet(NSMutableData *data, NSData *other);

@implementation NSMutableData

- (instancetype)initWithCapacity:(NSInteger)capacity {
    self = [super init];
    if (self) {
        _NashiDataReserveHint(self, capacity);
    }
    return self;
}

- (instancetype)initWithLength:(NSInteger)length {
    self = [super init];
    if (self && !_NashiDataZeroFill(self, length)) {
        [self release];
        return nil;
    }
    return self;
}

/* The getter is that of NSData, declared again for the setter. */
- (NSInteger)length {
    return [super length];
}

- (void)setLength:(NSInteger)length {
    _NashiDataSetLength(self, length);
}

- (void *)mutableBytes {
    return _NashiDataMutableBytes(self);
}

- (const void *)bytes {
    return [self mutableBytes];
}

- (void)appendBytes:(const void *)bytes length:(NSInteger)length {
    _NashiDataAppend(self, bytes, length);
}

- (void)appendData:(NSData *)other {
    _NashiDataAppendData(self, other);
}

- (void)increaseLengthBy:(NSInteger)extraLength {
    _NashiDataIncreaseLength(self, extraLength);
}

- (void)replaceBytesInRange:(NSRange)range withBytes:(const void *)bytes {
    _NashiDataReplaceRange(self, range.location, range.length, bytes);
}

- (void)replaceBytesInRange:(NSRange)range withBytes:(const void *)bytes length:(NSInteger)length {
    _NashiDataReplaceRangeWithLength(self, range.location, range.length, bytes, length);
}

- (void)resetBytesInRange:(NSRange)range {
    _NashiDataResetRange(self, range.location, range.length);
}

- (void)setData:(NSData *)data {
    _NashiDataSet(self, data);
}

/* A copy of a mutable object is an immutable one with its own bytes. */
- (id)copyWithZone:(NSZone *)zone {
    NSInteger length = [self length];
    return [[NSData alloc] initWithBytes:length == 0 ? NULL : [self bytes] length:length];
}

@end

@implementation NSPurgeableData

+ (id)allocWithZone:(NSZone *)zone {
    NASHI_UNIMPLEMENTED("NSPurgeableData.init");
}

@end
