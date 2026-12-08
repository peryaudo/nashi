// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Arrays: the bridging header of main.swift and the
// header of objc.m. Everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

void ATCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long ATChecks(void);
#define CHECK(holds, what) ATCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

// An object whose description is BOX.
@interface ATBox : NSObject
@end

// Objects that answer description with D and, from the second on, descriptionWithLocale: with L
// and descriptionWithLocale:indent: with I.
@interface ATOnlyD : NSObject
@end

@interface ATWithL : ATOnlyD
@end

@interface ATWithI : ATWithL
@end

// An array known to Foundation by its primitive members alone: the strings x, y and x again;
// it counts the calls of objectAtIndex:.
@interface ATTriple : NSArray
@property (nonatomic, readonly) long reads;
@end

// The checks made in Objective-C: fast enumeration, the count of mutations, the members of the
// two heads of the class cluster through the primitive members of a subclass.
void ATObjectiveCChecks(void);
