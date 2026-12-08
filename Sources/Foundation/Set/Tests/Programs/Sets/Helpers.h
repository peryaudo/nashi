// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Sets: the bridging header of main.swift and the
// header of objc.m. Everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

void STCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long STChecks(void);
#define CHECK(holds, what) STCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

// A set known to Foundation by its primitive members alone, which read the members of the set it
// was made from; it counts the calls of member:.
@interface STSet : NSSet
- (nonnull instancetype)initWithMembers:(nonnull NSSet *)members;
@property (nonatomic, readonly) long lookups;
@end

// An STSet that counts the calls of its two methods of block enumeration.
@interface STEnumerated : STSet
@property (nonatomic, readonly) long plainEnumerations;
@property (nonatomic, readonly) long optionEnumerations;
@end

// A mutable set known to Foundation by its primitive members alone.
@interface STMutableSet : NSMutableSet
@end

// Subclasses that override no primitive member.
@interface STBareSet : NSSet
@end

@interface STBareMutableSet : NSMutableSet
@end

// What -[NSSet initWithObjects:count:] does with a nil among the objects: it must not return.
void STNilMember(void);

// The checks made in Objective-C: fast enumeration, the count of mutations, the null object as
// Objective-C asks for it, the members of the two heads of the class cluster through the
// primitive members of a subclass.
void STObjectiveCChecks(void);
