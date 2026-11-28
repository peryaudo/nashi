// SPDX-License-Identifier: Apache-2.0
// The Objective-C and C declarations of the program Runtime: the bridging header of main.swift
// and the header of helpers.m (automatic reference counting), manual.m (manual) and plain.c.
// It includes every header of the module ObjectiveC.

#include <objc/objc-api.h>
#include <objc/objc.h>
#include <objc/NSObjCRuntime.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/objc-sync.h>
#include <objc/objc-exception.h>

// One check of the program: counts it and prints a line when it does not hold.
void RTCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long RTChecks(void);
#define CHECK(holds, what) RTCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

// plain.c: the headers read as C.
const char * _Nonnull RTPlainRootClassName(void);
long RTPlainChecks(void);

// What a client declares with the macros of <objc/objc-api.h>: an enumeration and options as
// the documentation shows NS_ENUM and NS_OPTIONS used, a variable and a function that plain.c
// defines.
typedef OBJC_ENUM(long, RTShade) {
    RTShadeDark = -1,
    RTShadeLight = 4
};
typedef OBJC_OPTIONS(unsigned long, RTSides) {
    RTSidesLeft = 1 << 0,
    RTSidesRight = 1 << 1
};
OBJC_EXTERN const long RTPlainValue;
OBJC_EXPORT RTSides RTPlainSides(RTShade shade);

#if defined(__OBJC__)

#include <objc/NSObject.h>
#include <objc/Protocol.h>

@protocol RTGreeting
- (long)greetingLength;
@end

// An object that counts how many of its class are alive.
@interface RTTracked : NSObject <RTGreeting>
@property (nonatomic) long count;
+ (long)live;
@end

// manual.m
id _Nonnull RTMakeAutoreleased(void);
// Puts a new RTTracked into the innermost pool and answers nothing, so that no caller takes the object out of the pool.
void RTAutoreleaseTracked(void);
void RTManualChecks(void);
long RTManualInitialized(void);

// helpers.m
void RTAutomaticChecks(void);
BOOL RTAnswerYes(void);
void RTSetFlag(BOOL * _Nonnull flag);

#endif
