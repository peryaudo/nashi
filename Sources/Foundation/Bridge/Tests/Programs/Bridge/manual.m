// SPDX-License-Identifier: Apache-2.0
// The part of the program Bridge that counts references itself: who owns the elements of an
// array of Foundation's own and what a copy costs. Compiled without automatic reference
// counting.

#import "Helpers.h"

@interface NSArray (FBUndeclaredManual)
- (void)getObjects:(id _Nonnull [_Nonnull])objects range:(NSRange)range;
@end

// An array of two objects that it does not retain, so that every count below is Foundation's.
@interface FBPair : NSArray {
  @public
    id _items[2];
}
@end

@implementation FBPair
- (NSUInteger)count {
    return 2;
}
- (id)objectAtIndex:(NSUInteger)index {
    return _items[index];
}
@end

void FBManualChecks(void) {
    NSObject *first = [[NSObject alloc] init], *second = [[NSObject alloc] init];
    FBPair *list = [[FBPair alloc] init];
    list->_items[0] = first;
    list->_items[1] = second;
    NSUInteger held = [first retainCount];

    NSArray *copy = [list copy];
    CHECK([first retainCount] == held + 1 && [second retainCount] == held + 1, "the copy of an array retains every element");
    CHECK([copy retainCount] == 1, "the caller owns the copy once");
    NSArray *again = [copy copy];
    CHECK(again == copy && [copy retainCount] == 2 && [first retainCount] == held + 1, "copying the immutable array retains it and no element");
    [again release];

    id got[2] = { nil, nil };
    [copy getObjects:got range:(NSRange){0, 2}];
    CHECK(got[0] == first && got[1] == second && [first retainCount] == held + 1, "getObjects:range: retains nothing");
    for (id object in copy) {
        (void)object;
    }
    CHECK([first retainCount] == held + 1 && [copy objectAtIndex:1] == second && [second retainCount] == held + 1, "reading and enumerating retain nothing");

    [copy release];
    CHECK([first retainCount] == held && [second retainCount] == held, "the array releases its elements when it is deallocated");
    [list release];

    NSMutableArray *mutable = [[NSMutableArray alloc] init];
    NSArray *emptied = [mutable copy];
    CHECK([mutable retainCount] == 1 && emptied != (NSArray *)mutable && [emptied retainCount] == 1 && [emptied count] == 0,
          "the caller owns an NSMutableArray once, and its copy is another object owned once");
    [emptied release];
    [mutable release];

    static const unichar units[3] = { 'o', 'n', 'e' };
    FBText *text = [[FBText alloc] initWithUnits:units count:3];
    NSString *string = [text copy];
    CHECK(string != (NSString *)text && [string retainCount] == 1 && [text retainCount] == 1, "the copy of a string is owned once and keeps nothing of the original");
    NSString *same = [string copy];
    CHECK(same == string && [string retainCount] == 2, "copying the immutable string retains it");
    [same release];
    [text release];
    CHECK([string length] == 3 && [string characterAtIndex:2] == 'e', "the copy outlives the original");
    [string release];
    [first release];
    [second release];
}
