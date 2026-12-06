// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Dictionaries: the bridging header of main.swift
// and the header of objc.m. Everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

void DTCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long DTChecks(void);
#define CHECK(holds, what) DTCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

// A dictionary known to Foundation by its primitive members alone, which read the entries of
// the dictionary it was made from; it counts the calls of objectForKey:.
@interface DTDictionary : NSDictionary
- (nonnull instancetype)initWithEntries:(nonnull NSDictionary *)entries;
@property (nonatomic, readonly) long lookups;
@end

// A DTDictionary that counts the calls of its two methods of block enumeration.
@interface DTEnumerated : DTDictionary
@property (nonatomic, readonly) long plainEnumerations;
@property (nonatomic, readonly) long optionEnumerations;
@end

// A mutable dictionary known to Foundation by its primitive members alone.
@interface DTMutableDictionary : NSMutableDictionary
@end

// Subclasses that override no primitive member.
@interface DTBareDictionary : NSDictionary
@end

@interface DTBareMutableDictionary : NSMutableDictionary
@end

// An object that answers description, descriptionWithLocale: and descriptionWithLocale:indent:
// with the letters D, L and I.
@interface DTDescribed : NSObject
@end

// An array known to Foundation by its primitive members alone: the strings x and y.
@interface DTPair : NSArray
@end

// What descriptionWithLocale:indent: of `array` answers with no locale.
NSString *_Nonnull DTDescribeArray(NSArray *_Nonnull array, NSUInteger level);

// The checks made in Objective-C: fast enumeration, the count of mutations, the members of
// the two heads of the class cluster through the primitive members of a subclass.
void DTObjectiveCChecks(void);
