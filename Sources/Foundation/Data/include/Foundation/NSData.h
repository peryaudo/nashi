// SPDX-License-Identifier: Apache-2.0
// The classes NSData and NSMutableData as Objective-C classes, which CFDataRef and CFMutableDataRef
// bridge with (CoreGraphics/CFData.h). NSData.swift implements them and states their sources.
// The members without a selector are Swift's and are in that file alone.

#ifndef _FOUNDATION_NSDATA_H_
#define _FOUNDATION_NSDATA_H_

#include <Foundation/NSCoder.h>
#include <Foundation/NSRange.h>
#include <_FoundationCShims/NashiDataOptions.h>

#if defined(__OBJC__)

#define NASHI_SWIFT(name) __attribute__((swift_name(name)))

// NSCoding is defined in the Swift overlay. This protocol gives the Clang
// importer the initializer requirement when it imports the class.
__attribute__((availability(swift, unavailable)))
@protocol _NashiDataCodingInitializer
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder;
@end

__attribute__((swift_bridge("FoundationEssentials.Data")))
@interface NSData : NSObject <NSCopying, NSMutableCopying>

- (nonnull instancetype)initWithBytes:(const void *_Nullable)bytes length:(NSInteger)length
    NASHI_SWIFT("init(bytes:length:)");
- (nonnull instancetype)initWithBytesNoCopy:(void *_Nonnull)bytes length:(NSInteger)length
    NASHI_SWIFT("init(bytesNoCopy:length:)");
- (nonnull instancetype)initWithBytesNoCopy:(void *_Nonnull)bytes length:(NSInteger)length freeWhenDone:(BOOL)b
    NASHI_SWIFT("init(bytesNoCopy:length:freeWhenDone:)");
#if __has_feature(blocks)
- (nonnull instancetype)initWithBytesNoCopy:(void *_Nonnull)bytes
                                     length:(NSInteger)length
                                deallocator:(void (^_Nullable)(void *_Nonnull, NSInteger))deallocator
    NASHI_SWIFT("init(bytesNoCopy:length:deallocator:)");
#endif
- (nonnull instancetype)initWithData:(nonnull NSData *)data NASHI_SWIFT("init(data:)");
- (nullable instancetype)initWithContentsOfFile:(nonnull NSString *)path NASHI_SWIFT("init(contentsOfFile:)");
- (nullable instancetype)initWithContentsOfFile:(nonnull NSString *)path
                                        options:(NSDataReadingOptions)readOptionsMask
                                          error:(NSError *_Nullable *_Nullable)error
    NASHI_SWIFT("init(contentsOfFile:options:)");
- (nullable instancetype)initWithContentsOfMappedFile:(nonnull NSString *)path
    NASHI_SWIFT("init(contentsOfMappedFile:)")
    __attribute__((availability(ios, introduced=2.0, deprecated=8.0, message="Use init(contentsOfFile:options:) with .mappedIfSafe")));
+ (nullable id)dataWithContentsOfMappedFile:(nonnull NSString *)path
    NASHI_SWIFT("dataWithContentsOfMappedFile(_:)")
    __attribute__((availability(ios, introduced=2.0, deprecated=8.0, message="Use init(contentsOfFile:options:) with .mappedIfSafe")));
- (nullable instancetype)initWithBase64EncodedString:(nonnull NSString *)base64String
                                             options:(NSDataBase64DecodingOptions)options
    NASHI_SWIFT("init(base64Encoded:options:)");
- (nullable instancetype)initWithBase64EncodedData:(nonnull NSData *)base64Data
                                           options:(NSDataBase64DecodingOptions)options
    NASHI_SWIFT("init(base64Encoded:options:)");
- (void)encodeWithCoder:(nonnull NSCoder *)coder NASHI_SWIFT("encode(with:)");
@property (class, readonly) BOOL supportsSecureCoding;

@property (readonly) NSInteger length;
@property (readonly, nonnull) const void *bytes;
- (void)getBytes:(void *_Nonnull)buffer NASHI_SWIFT("getBytes(_:)")
    __attribute__((availability(ios, introduced=2.0, deprecated=8.0, message="Use getBytes(_:length:) instead")));
- (void)getBytes:(void *_Nonnull)buffer length:(NSInteger)length NASHI_SWIFT("getBytes(_:length:)");
- (void)getBytes:(void *_Nonnull)buffer range:(NSRange)range NASHI_SWIFT("getBytes(_:range:)");
- (nonnull NSData *)subdataWithRange:(NSRange)range NASHI_SWIFT("subdata(with:)");
- (NSRange)rangeOfData:(nonnull NSData *)dataToFind options:(NSDataSearchOptions)mask range:(NSRange)searchRange
    NASHI_SWIFT("range(of:options:in:)");
- (BOOL)isEqualToData:(nonnull NSData *)other NASHI_SWIFT("isEqual(to:)");
- (nonnull NSString *)base64EncodedStringWithOptions:(NSDataBase64EncodingOptions)options
    NASHI_SWIFT("base64EncodedString(options:)");
- (nonnull NSData *)base64EncodedDataWithOptions:(NSDataBase64EncodingOptions)options
    NASHI_SWIFT("base64EncodedData(options:)");
- (BOOL)writeToFile:(nonnull NSString *)path atomically:(BOOL)useAuxiliaryFile
    NASHI_SWIFT("write(toFile:atomically:)");
- (BOOL)writeToFile:(nonnull NSString *)path
            options:(NSDataWritingOptions)writeOptionsMask
              error:(NSError *_Nullable *_Nullable)error
    NASHI_SWIFT("write(toFile:options:)");

@end

// A category, so that the Swift implementation of the class does not have to hold the
// initializer, which DataSupport.m does.
@interface NSData (NashiCoding) <_NashiDataCodingInitializer>
@end

OBJC_VISIBLE
@interface NSMutableData : NSData

- (nullable instancetype)initWithCapacity:(NSInteger)capacity NASHI_SWIFT("init(capacity:)");
- (nullable instancetype)initWithLength:(NSInteger)length NASHI_SWIFT("init(length:)");

@property NSInteger length;
@property (readonly, nonnull) void *mutableBytes;
- (void)appendBytes:(const void *_Nonnull)bytes length:(NSInteger)length NASHI_SWIFT("append(_:length:)");
- (void)appendData:(nonnull NSData *)other NASHI_SWIFT("append(_:)");
- (void)increaseLengthBy:(NSInteger)extraLength NASHI_SWIFT("increaseLength(by:)");
- (void)replaceBytesInRange:(NSRange)range withBytes:(const void *_Nonnull)bytes
    NASHI_SWIFT("replaceBytes(in:withBytes:)");
- (void)replaceBytesInRange:(NSRange)range
                  withBytes:(const void *_Nullable)replacementBytes
                     length:(NSInteger)replacementLength
    NASHI_SWIFT("replaceBytes(in:withBytes:length:)");
- (void)resetBytesInRange:(NSRange)range NASHI_SWIFT("resetBytes(in:)");
- (void)setData:(nonnull NSData *)data NASHI_SWIFT("setData(_:)");

@end

// Not implemented: making one traps (DataSupport.m).
OBJC_VISIBLE
@interface NSPurgeableData : NSMutableData
@end

#undef NASHI_SWIFT

#endif
#endif
