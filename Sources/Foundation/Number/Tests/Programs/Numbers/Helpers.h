// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Numbers, as main.swift sees it: functions that send a
// value or a number the message of one selector of the Objective-C names (send.m), so that the
// selectors are checked and not only the Swift names.

#import <Foundation/Foundation.h>

id _Nonnull NumbersInitWithBool(BOOL value);
id _Nonnull NumbersInitWithChar(signed char value);
id _Nonnull NumbersInitWithUnsignedChar(unsigned char value);
id _Nonnull NumbersInitWithShort(short value);
id _Nonnull NumbersInitWithUnsignedShort(unsigned short value);
id _Nonnull NumbersInitWithInt(int value);
id _Nonnull NumbersInitWithUnsignedInt(unsigned int value);
id _Nonnull NumbersInitWithInteger(long value);
id _Nonnull NumbersInitWithUnsignedInteger(unsigned long value);
id _Nonnull NumbersInitWithLongLong(long long value);
id _Nonnull NumbersInitWithUnsignedLongLong(unsigned long long value);
id _Nonnull NumbersInitWithFloat(float value);
id _Nonnull NumbersInitWithDouble(double value);
id _Nonnull NumbersInitWithBytes(const void *_Nonnull value, const char *_Nonnull type);

BOOL NumbersBoolValue(id _Nonnull number);
signed char NumbersCharValue(id _Nonnull number);
unsigned char NumbersUnsignedCharValue(id _Nonnull number);
short NumbersShortValue(id _Nonnull number);
unsigned short NumbersUnsignedShortValue(id _Nonnull number);
int NumbersIntValue(id _Nonnull number);
unsigned int NumbersUnsignedIntValue(id _Nonnull number);
long NumbersIntegerValue(id _Nonnull number);
unsigned long NumbersUnsignedIntegerValue(id _Nonnull number);
long long NumbersLongLongValue(id _Nonnull number);
unsigned long long NumbersUnsignedLongLongValue(id _Nonnull number);
float NumbersFloatValue(id _Nonnull number);
double NumbersDoubleValue(id _Nonnull number);

NSString *_Nonnull NumbersStringValue(id _Nonnull number);
NSString *_Nonnull NumbersDescription(id _Nonnull value);
NSString *_Nonnull NumbersDebugDescription(id _Nonnull value);
NSString *_Nonnull NumbersDescriptionWithLocale(id _Nonnull number, id _Nullable locale);
BOOL NumbersIsEqualToNumber(id _Nonnull number, id _Nonnull other);
BOOL NumbersIsEqualToValue(id _Nonnull value, id _Nonnull other);
BOOL NumbersIsEqual(id _Nonnull value, id _Nullable other);
unsigned long NumbersHash(id _Nonnull value);
const char *_Nonnull NumbersObjCType(id _Nonnull value);
void NumbersGetValue(id _Nonnull value, void *_Nonnull buffer);
void NumbersGetValueSize(id _Nonnull value, void *_Nonnull buffer, unsigned long size);
void *_Nullable NumbersPointerValue(id _Nonnull value);
id _Nullable NumbersNonretainedObjectValue(id _Nonnull value);
NSRange NumbersRangeValue(id _Nonnull value);
id _Nonnull NumbersCopy(id _Nonnull value);
id _Nonnull NumbersLocale(NSString *_Nonnull identifier);
BOOL NumbersResponds(Class _Nonnull type, const char *_Nonnull selector);
