// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md C1-C3. An open enum keeps unknown raw values.
// The class is defined in FoundationEssentials. Its Objective-C declaration lets
// the imported classes supply the required initializer of NSCoding.

#ifndef _FOUNDATION_NSCODER_H_
#define _FOUNDATION_NSCODER_H_

#include <Foundation/NSArray.h>
#include <Foundation/NSDictionary.h>
#include <Foundation/NSError.h>
#include <Foundation/NSNull.h>
#include <Foundation/NSSet.h>
#include <Foundation/NSString.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSDecodingFailurePolicy : NSInteger NSDecodingFailurePolicy;
enum NSDecodingFailurePolicy : NSInteger {
    NSDecodingFailurePolicyRaiseException __attribute__((swift_name("raiseException"))) = 0,
    NSDecodingFailurePolicySetErrorAndReturn __attribute__((swift_name("setErrorAndReturn"))) = 1,
};

enum : NSInteger {
    NSCoderErrorMinimum = 4864,
    NSCoderErrorMaximum = 4991,
    NSCoderReadCorruptError = 4864,
    NSCoderValueNotFoundError = 4865,
    NSCoderInvalidValueError = 4866,
};

#if defined(__OBJC__)
typedef NSString *NSExceptionName __attribute__((swift_newtype(struct)));

__attribute__((swift_private, swift_bridge("FoundationEssentials.NSCoder")))
@interface NSCoder : NSObject
@end

#define NASHI_CODING_INIT(cls) \
    @interface cls (NSCoding) \
    - (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder; \
    @end

NASHI_CODING_INIT(NSString)
NASHI_CODING_INIT(NSError)
NASHI_CODING_INIT(NSArray)
NASHI_CODING_INIT(NSDictionary)
NASHI_CODING_INIT(NSSet)
NASHI_CODING_INIT(NSNull)
#undef NASHI_CODING_INIT
#endif
#endif
