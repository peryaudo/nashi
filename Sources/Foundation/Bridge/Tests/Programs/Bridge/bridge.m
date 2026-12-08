// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the program Bridge, under automatic reference counting.

#import "Helpers.h"
#import <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Members of the two classes that Foundation implements for the Swift standard library and
// its headers do not declare yet, as the documentation declares them.
@interface NSString (FBUndeclared)
- (BOOL)getBytes:(nullable void *)buffer maxLength:(NSUInteger)maxLength usedLength:(nullable NSUInteger *)usedLength encoding:(NSUInteger)encoding
         options:(NSUInteger)options range:(NSRange)range remainingRange:(nullable NSRange *)leftover;
- (NSInteger)compare:(nonnull NSString *)string options:(NSUInteger)options range:(NSRange)range locale:(nullable id)locale;
@end
@interface NSArray (FBUndeclared)
- (void)getObjects:(id _Nonnull __unsafe_unretained [_Nonnull])objects range:(NSRange)range;
@end

static NSRange R(NSUInteger location, NSUInteger length) {
    NSRange range = { location, length };
    return range;
}

enum { ASCII = 1, UTF8 = 4, UTF16 = 10, Literal = 2 };

static long checks;

void FBCheck(int holds, const char *what, const char *file, int line) {
    checks += 1;
    if (!holds) {
        printf("FAILED (%s:%d): %s\n", file, line, what);
        fflush(stdout);
    }
}

long FBChecks(void) {
    return checks;
}

@implementation FBText {
    unichar *_units;
    NSUInteger _count;
}

- (instancetype)initWithUnits:(const unichar *)units count:(NSUInteger)count {
    self = [super init];
    if (self) {
        _units = malloc((count ? count : 1) * sizeof(unichar));
        memcpy(_units, units, count * sizeof(unichar));
        _count = count;
    }
    return self;
}

- (NSUInteger)length {
    return _count;
}

- (unichar)characterAtIndex:(NSUInteger)index {
    if (index >= _count) {
        abort();
    }
    return _units[index];
}

- (void)setUnit:(unichar)unit atIndex:(NSUInteger)index {
    _units[index] = unit;
}

- (void)dealloc {
    free(_units);
}

@end

@implementation FBList {
    __strong id *_items;
    NSUInteger _count;
}

- (instancetype)initWithItems:(const id __unsafe_unretained [])items count:(NSUInteger)count {
    self = [super init];
    if (self) {
        _items = (__strong id *)calloc(count ? count : 1, sizeof(id));
        for (NSUInteger index = 0; index < count; index++) {
            _items[index] = items[index];
        }
        _count = count;
    }
    return self;
}

- (NSUInteger)count {
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index {
    if (index >= _count) {
        abort();
    }
    _reads += 1;
    return _items[index];
}

- (void)setItem:(id)item atIndex:(NSUInteger)index {
    _items[index] = item;
}

- (void)dealloc {
    for (NSUInteger index = 0; index < _count; index++) {
        _items[index] = nil;
    }
    free(_items);
}

@end

@implementation FBBareString
@end

@implementation FBBareList
@end

@implementation FBBareMutableList
@end

@implementation FBMutablePair {
    id _items[2];
}

- (instancetype)init {
    if ((self = [super init])) {
        _items[0] = [[NSObject alloc] init];
        _items[1] = [[NSObject alloc] init];
    }
    return self;
}

- (NSUInteger)count {
    return 2;
}

- (id)objectAtIndex:(NSUInteger)index {
    if (index >= 2) {
        abort();
    }
    return _items[index];
}

@end

// "w0", "w1", ...: the word of an index, as a string of its own class.
static FBText *word(long index) {
    char digits[32];
    int count = snprintf(digits, sizeof digits, "w%ld", index);
    unichar units[32];
    for (int at = 0; at < count; at++) {
        units[at] = (unichar)digits[at];
    }
    return [[FBText alloc] initWithUnits:units count:(NSUInteger)count];
}

static FBList *words(long count) {
    __strong id *items = (__strong id *)calloc(count ? count : 1, sizeof(id));
    for (long index = 0; index < count; index++) {
        items[index] = word(index);
    }
    FBList *list = [[FBList alloc] initWithItems:items count:(NSUInteger)count];
    for (long index = 0; index < count; index++) {
        items[index] = nil;
    }
    free(items);
    return list;
}

static FBList *mixed(void) {
    id items[3] = { word(0), [[NSObject alloc] init], word(2) };
    return [[FBList alloc] initWithItems:items count:3];
}

NSString *FBMakeText(const unichar *units, long count) {
    return [[FBText alloc] initWithUnits:units count:(NSUInteger)count];
}

NSString *FBNoText(void) {
    return nil;
}

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
NSString *FBNoTextAgainstItsDeclaration(void) {
    return nil;
}

NSArray<NSString *> *FBNoWordsAgainstTheirDeclaration(void) {
    return nil;
}
#pragma clang diagnostic pop

NSArray<NSString *> *FBMakeWords(long count) {
    return words(count);
}

NSArray *FBMakeMixed(void) {
    return mixed();
}

id FBTextObject(const unichar *units, long count) {
    return [[FBText alloc] initWithUnits:units count:(NSUInteger)count];
}

id FBWordsObject(long count) {
    return words(count);
}

id FBMixedObject(void) {
    return mixed();
}

long FBLength(NSString *string) {
    return (long)string.length;
}

long FBUnit(NSString *string, long index) {
    return [string characterAtIndex:(NSUInteger)index];
}

long FBUnitSum(NSString *string) {
    NSUInteger length = string.length;
    unichar *units = malloc((length + 1) * sizeof(unichar));
    units[length] = 0x7777;
    [string getCharacters:units range:R(0, length)];
    long sum = units[length] == 0x7777 ? 0 : -1000000;
    for (NSUInteger index = 0; index < length; index++) {
        sum += units[index];
    }
    free(units);
    return sum;
}

BOOL FBIsString(id object) {
    return [object isKindOfClass:[NSString class]];
}

BOOL FBIsArray(id object) {
    return [object isKindOfClass:[NSArray class]];
}

BOOL FBEqual(id left, id right) {
    return [left isEqual:right];
}

const char *FBClassName(id object) {
    return object_getClassName(object);
}

long FBCount(NSArray *array) {
    return (long)array.count;
}

long FBLengthsByIndex(NSArray<NSString *> *list) {
    long sum = 0;
    for (NSUInteger index = 0; index < list.count; index++) {
        sum += (long)[list objectAtIndex:index].length;
    }
    return sum;
}

long FBLengthsByEnumeration(NSArray<NSString *> *list) {
    long sum = 0;
    for (NSString *string in list) {
        sum += (long)string.length;
    }
    return sum;
}

id FBObjectAt(NSArray *array, long index) {
    return [array objectAtIndex:(NSUInteger)index];
}

id FBCopy(id object) {
    return [object copy];
}

NSString *FBSameText(NSString *string) {
    return string;
}

NSArray *FBSameArray(NSArray *array) {
    return array;
}

static BOOL sameUnits(NSString *string, const unichar *units, NSUInteger count) {
    if (string.length != count) {
        return NO;
    }
    for (NSUInteger index = 0; index < count; index++) {
        if ([string characterAtIndex:index] != units[index]) {
            return NO;
        }
    }
    return YES;
}

// "a", U+68A8, U+1F350 as a surrogate pair, "z".
static const unichar pear[5] = { 'a', 0x68A8, 0xD83C, 0xDF50, 'z' };

static void stringChecks(void) {
    NSString *empty = [[NSString alloc] init];
    CHECK(empty != nil && empty.length == 0 && [empty isKindOfClass:[NSString class]], "an NSString made by init is the empty string");
    CHECK([[NSString new] length] == 0 && [empty copy] == empty, "the empty string is immutable: its copy is itself");

    FBText *text = [[FBText alloc] initWithUnits:pear count:5];
    CHECK(object_getClass(text) == [FBText class] && [text isKindOfClass:[NSString class]], "allocating a subclass gives the subclass");
    unichar part[5] = { 1, 1, 1, 1, 1 };
    [text getCharacters:part + 1 range:R(1, 3)];
    CHECK(part[0] == 1 && part[1] == 0x68A8 && part[2] == 0xD83C && part[3] == 0xDF50 && part[4] == 1, "getCharacters:range: reads the range through the primitive methods");
    [text getCharacters:part range:R(5, 0)];
    CHECK(part[0] == 1, "an empty range at the end reads nothing");

    NSString *copy = [text copy];
    CHECK(copy != text && object_getClass(copy) != [FBText class] && [copy isKindOfClass:[NSString class]], "the copy of a subclass's string is a string of Foundation's own");
    CHECK(sameUnits(copy, pear, 5), "the copy has the code units of the original");
    // The length, then four units joined in 32 bits and one more, each step times 257, and the
    // sum with itself shifted by the length (docs/spec/Foundation/NSString.md, A10).
    CHECK([text hash] == 0x1D1045A94094UL, "the hash of a subclass's string is made of its code units");
    CHECK([copy hash] == [text hash] && [[copy copy] hash] == [text hash], "the copy hashes like the original");
    // A U+FEFF that begins the text of a subclass's string is a code unit like any other.
    static const unichar marked[2] = { 0xFEFF, 'x' };
    for (NSUInteger count = 1; count <= 2; count++) {
        FBText *withMark = [[FBText alloc] initWithUnits:marked count:count];
        NSString *markCopy = [withMark copy], *madeOfIt = [[NSString alloc] initWithString:withMark];
        CHECK(sameUnits(markCopy, marked, count) && [withMark isEqual:markCopy] && [markCopy hash] == [withMark hash], "the copy of a subclass's string keeps a mark at its start");
        CHECK(sameUnits(madeOfIt, marked, count) && [madeOfIt isEqual:withMark], "a string made of a subclass's string keeps a mark at its start");
    }
    unichar whole[5] = { 0 };
    [copy getCharacters:whole range:R(0, 5)];
    CHECK(memcmp(whole, pear, sizeof pear) == 0, "getCharacters:range: of the copy");
    [copy getCharacters:whole range:R(4, 1)];
    CHECK(whole[0] == 'z' && whole[1] == 0x68A8, "getCharacters:range: of the copy reads a range inside");
    [text setUnit:'b' atIndex:0];
    CHECK([copy characterAtIndex:0] == 'a' && [text characterAtIndex:0] == 'b', "the copy does not follow a change of the original");
    CHECK([copy copy] == copy, "the copy is immutable: its copy is itself");
    [text setUnit:'a' atIndex:0];

    // UTF-8: 1 + 3 + 4 + 1 bytes.
    uint8_t bytes[16];
    memset(bytes, 0xAA, sizeof bytes);
    NSUInteger used = 99;
    NSRange left = { 99, 99 };
    BOOL some = [text getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:UTF8 options:0 range:R(0, 5) remainingRange:&left];
    static const uint8_t expected[9] = { 'a', 0xE6, 0xA2, 0xA8, 0xF0, 0x9F, 0x8D, 0x90, 'z' };
    CHECK(some && used == 9 && left.location == 5 && left.length == 0 && memcmp(bytes, expected, 9) == 0 && bytes[9] == 0xAA, "getBytes writes the UTF-8 of the range and nothing after it");
    memset(bytes, 0xAA, sizeof bytes);
    some = [text getBytes:bytes maxLength:7 usedLength:&used encoding:UTF8 options:0 range:R(0, 5) remainingRange:&left];
    CHECK(some && used == 4 && left.location == 2 && left.length == 3 && bytes[3] == 0xA8 && bytes[4] == 0xAA, "getBytes stops before a character the buffer has no room for");
    some = [text getBytes:bytes maxLength:0 usedLength:&used encoding:UTF8 options:0 range:R(0, 5) remainingRange:&left];
    CHECK(!some && used == 0 && left.location == 0 && left.length == 5, "getBytes into a buffer without room converts nothing");
    some = [text getBytes:NULL maxLength:0 usedLength:&used encoding:UTF8 options:0 range:R(1, 3) remainingRange:&left];
    CHECK(some && used == 7 && left.location == 4 && left.length == 0, "getBytes without a buffer counts the bytes of the range");
    some = [text getBytes:bytes maxLength:sizeof bytes usedLength:NULL encoding:UTF8 options:0 range:R(4, 1) remainingRange:NULL];
    CHECK(some && bytes[0] == 'z', "getBytes takes no place for the used length and the remaining range");
    some = [text getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:ASCII options:0 range:R(0, 5) remainingRange:&left];
    CHECK(some && used == 1 && left.location == 1 && left.length == 4 && bytes[0] == 'a', "getBytes stops at a character ASCII does not have");
    some = [text getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:ASCII options:0 range:R(1, 4) remainingRange:&left];
    CHECK(!some && used == 0 && left.location == 1 && left.length == 4, "getBytes answers NO when no character was converted");
    some = [text getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:UTF8 options:0 range:R(0, 3) remainingRange:&left];
    CHECK(some && used == 4 && left.location == 2 && left.length == 1, "getBytes stops at half a surrogate pair");
    some = [text getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:UTF8 options:0 range:R(3, 2) remainingRange:&left];
    CHECK(!some && used == 0 && left.location == 3 && left.length == 2, "getBytes converts no low surrogate that stands alone");
    static const unichar edges[4] = { 0x7F, 0x80, 0x7FF, 0x800 };
    some = [[[FBText alloc] initWithUnits:edges count:4] getBytes:bytes maxLength:sizeof bytes usedLength:&used encoding:UTF8 options:0 range:R(0, 4) remainingRange:&left];
    static const uint8_t edgeBytes[8] = { 0x7F, 0xC2, 0x80, 0xDF, 0xBF, 0xE0, 0xA0, 0x80 };
    CHECK(some && used == 8 && memcmp(bytes, edgeBytes, 8) == 0, "getBytes at the edges of the one, two and three byte forms");

    static const unichar shorter[4] = { 'a', 0x68A8, 0xD83C, 0xDF50 };
    static const unichar greater[5] = { 'a', 0x68A9, 0xD83C, 0xDF50, 'z' };
    FBText *same = [[FBText alloc] initWithUnits:pear count:5];
    CHECK([text compare:same options:Literal range:R(0, 5) locale:nil] == 0 && [copy compare:text options:Literal range:R(0, 5) locale:nil] == 0, "a literal comparison of equal code units is 0");
    CHECK([text compare:[[FBText alloc] initWithUnits:greater count:5] options:Literal range:R(0, 5) locale:nil] == -1, "a smaller code unit orders first");
    CHECK([[[FBText alloc] initWithUnits:greater count:5] compare:text options:Literal range:R(0, 5) locale:nil] == 1, "a greater code unit orders last");
    CHECK([text compare:[[FBText alloc] initWithUnits:shorter count:4] options:Literal range:R(0, 5) locale:nil] == 1
          && [[[FBText alloc] initWithUnits:shorter count:4] compare:text options:Literal range:R(0, 4) locale:nil] == -1, "a prefix orders before the longer string");
    CHECK([text compare:[[FBText alloc] initWithUnits:shorter count:4] options:Literal range:R(0, 4) locale:nil] == 0
          && [text compare:[[FBText alloc] initWithUnits:pear + 1 count:3] options:Literal range:R(1, 3) locale:nil] == 0
          && [text compare:empty options:Literal range:R(5, 0) locale:nil] == 0, "the comparison takes the range of the receiver and the whole of the other string");

    // Equality by the code units, whichever side is the string of which class.
    CHECK([text isEqual:same] && [same isEqual:text] && [copy isEqual:text] && [text isEqual:copy] && [[text copy] isEqual:text], "strings of the same code units are equal, in both directions");
    CHECK([text isEqual:text] && [empty isEqual:[[NSString alloc] init]] && [empty isEqual:[[FBText alloc] initWithUnits:pear count:0]]
          && [[[FBText alloc] initWithUnits:pear count:0] isEqual:empty], "a string equals itself, and empty strings are equal");
    FBText *other = [[FBText alloc] initWithUnits:greater count:5], *prefix = [[FBText alloc] initWithUnits:shorter count:4];
    CHECK(![text isEqual:other] && ![other isEqual:text] && ![copy isEqual:other] && ![other isEqual:copy], "strings that differ in one code unit are not equal");
    CHECK(![text isEqual:prefix] && ![prefix isEqual:text] && ![copy isEqual:prefix] && ![empty isEqual:text] && ![text isEqual:empty], "strings of different lengths are not equal");
    id array = [[NSArray alloc] init];
    CHECK(![text isEqual:nil] && ![text isEqual:[[NSObject alloc] init]] && ![empty isEqual:array] && ![copy isEqual:[NSString class]], "a string equals no object that is not a string");

    unsigned long stringType = CFStringGetTypeID();
    CHECK(stringType != 0 && CFStringGetTypeID() == stringType, "CFStringGetTypeID answers one number that is not 0");
    CHECK(CFGetTypeID(text) == stringType && CFGetTypeID(copy) == stringType && CFGetTypeID(empty) == stringType
          && CFGetTypeID([[FBBareString alloc] init]) == stringType, "every string, of Foundation's class or a subclass, is of the string type");
}

static void arrayChecks(void) {
    NSArray *empty = [[NSArray alloc] init];
    CHECK(empty != nil && empty.count == 0 && [empty isKindOfClass:[NSArray class]], "an NSArray made by init is the empty array");
    CHECK([[NSArray new] count] == 0 && [empty copy] == empty, "the empty array is immutable: its copy is itself");
    long seen = 0;
    for (id object in empty) {
        (void)object;
        seen += 1;
    }
    CHECK(seen == 0, "the empty array enumerates nothing");

    FBList *list = words(40);
    CHECK(object_getClass(list) == [FBList class] && [list isKindOfClass:[NSArray class]] && list.count == 40, "allocating a subclass gives the subclass");
    NSArray *copy = [list copy];
    CHECK(copy != list && object_getClass(copy) != [FBList class] && [copy isKindOfClass:[NSArray class]] && copy.count == 40, "the copy of a subclass's array is an array of Foundation's own");
    BOOL identical = YES;
    for (NSUInteger index = 0; index < 40; index++) {
        identical = identical && [copy objectAtIndex:index] == [list objectAtIndex:index];
    }
    CHECK(identical, "the copy holds the objects of the original, in their order");
    CHECK([copy copy] == copy, "the copy is immutable: its copy is itself");
    id first = [list objectAtIndex:0];
    [list setItem:word(99) atIndex:0];
    CHECK([copy objectAtIndex:0] == first && [list objectAtIndex:0] != first, "the copy does not follow a change of the original");
    [list setItem:first atIndex:0];

    // Enumeration: more elements than one buffer of the loop takes, in order, each once.
    NSArray *both[2] = { list, copy };
    for (int which = 0; which < 2; which++) {
        NSArray *array = both[which];
        NSUInteger at = 0;
        BOOL ordered = YES;
        for (id object in array) {
            ordered = ordered && at < 40 && object == [copy objectAtIndex:at];
            at += 1;
        }
        CHECK(ordered && at == 40, array == list ? "for-in over a subclass's array, through the primitive methods" : "for-in over Foundation's own array");
    }
    CHECK(FBLengthsByEnumeration((NSArray<NSString *> *)list) == 10 * 2 + 30 * 3 && FBLengthsByIndex((NSArray<NSString *> *)copy) == 110, "the elements are the words");

    for (int which = 0; which < 2; which++) {
        NSArray *array = both[which];
        __unsafe_unretained id got[6] = { nil, nil, nil, nil, nil, nil };
        [array getObjects:got + 1 range:R(37, 3)];
        CHECK(got[0] == nil && got[1] == [copy objectAtIndex:37] && got[3] == [copy objectAtIndex:39] && got[4] == nil, "getObjects:range: writes the range and nothing else");
        [array getObjects:got range:R(40, 0)];
        CHECK(got[0] == nil, "an empty range at the end writes nothing");
    }

    // Equality by the elements: other objects with the same code units at each index.
    FBList *three = words(3), *again = words(3);
    NSArray *threeCopy = [three copy];
    CHECK([three objectAtIndex:1] != [again objectAtIndex:1] && [three isEqual:again] && [again isEqual:three] && [threeCopy isEqual:again] && [again isEqual:threeCopy]
          && [[three copy] isEqual:three], "arrays of equal elements are equal, in both directions");
    CHECK([three isEqual:three] && [empty isEqual:[[NSArray alloc] init]] && [empty isEqual:words(0)] && [words(0) isEqual:empty], "an array equals itself, and empty arrays are equal");
    [again setItem:word(7) atIndex:2];
    CHECK(![three isEqual:again] && ![again isEqual:three] && ![threeCopy isEqual:again] && ![again isEqual:threeCopy], "arrays that differ in one element are not equal");
    CHECK(![three isEqual:words(2)] && ![words(2) isEqual:three] && ![threeCopy isEqual:words(4)] && ![empty isEqual:three] && ![three isEqual:empty], "arrays of different counts are not equal");
    id only[1] = { word(0) };
    id oneWord = [[FBList alloc] initWithItems:only count:1];
    CHECK(![three isEqual:nil] && ![three isEqual:[[NSObject alloc] init]] && ![empty isEqual:[[NSString alloc] init]] && ![oneWord isEqual:word(0)] && ![word(0) isEqual:oneWord],
          "an array equals no object that is not an array");
    id identities[2] = { [[NSObject alloc] init], [[NSObject alloc] init] };
    id sameObjects = [[FBList alloc] initWithItems:identities count:2], sameAgain = [[FBList alloc] initWithItems:identities count:2];
    identities[1] = [[NSObject alloc] init];
    CHECK([sameObjects isEqual:sameAgain] && ![sameObjects isEqual:[[FBList alloc] initWithItems:identities count:2]], "the elements are compared by their own isEqual:");

    CHECK(class_getSuperclass(objc_lookUpClass("NSMutableArray")) == [NSArray class], "the class NSMutableArray exists below NSArray");
    CHECK(class_getSuperclass(objc_lookUpClass("NSDictionary")) == [NSObject class] && class_getSuperclass(objc_lookUpClass("NSSet")) == [NSObject class]
          && class_getSuperclass(objc_lookUpClass("NSEnumerator")) == [NSObject class], "the classes NSDictionary, NSSet and NSEnumerator exist");
}

static void mutableArrayChecks(void) {
    NSMutableArray *made = [[NSMutableArray alloc] init], *another = [NSMutableArray new];
    NSArray *empty = [[NSArray alloc] init];
    CHECK(made != nil && made.count == 0 && [made count] == 0 && another.count == 0, "an NSMutableArray made by init is empty");
    CHECK([made isKindOfClass:[NSMutableArray class]] && [made isKindOfClass:[NSArray class]] && [made isKindOfClass:[NSObject class]] && ![made isKindOfClass:[NSString class]]
          && ![empty isKindOfClass:[NSMutableArray class]] && [NSMutableArray class] != [NSArray class] && FBIsArray(made) && !FBIsString(made),
          "it is of a kind of NSMutableArray and of NSArray, and an NSArray is of no kind of NSMutableArray");
    CHECK(made != another && [made isEqual:made] && [made isEqual:another] && [another isEqual:made] && [made isEqual:empty] && [empty isEqual:made] && [made isEqual:words(0)],
          "two of them are two objects, equal to each other and to every empty array");
    CHECK(![made isEqual:nil] && ![made isEqual:[[NSObject alloc] init]] && ![made isEqual:words(1)] && ![words(1) isEqual:made] && ![made isEqual:[[NSString alloc] init]]
          && ![made isEqual:[NSMutableArray class]], "and to nothing else");
    CHECK([made hash] == 0 && [another hash] == [made hash], "the hash of an empty NSMutableArray is its count");
    int seen = 0;
    for (id object in made) {
        (void)object;
        seen += 1;
    }
    __unsafe_unretained id got[2] = { nil, nil };
    [made getObjects:got range:R(0, 0)];
    NSArray *copy = [made copy];
    CHECK(seen == 0 && got[0] == nil && copy != made && copy.count == 0 && [copy isKindOfClass:[NSArray class]] && ![copy isKindOfClass:[NSMutableArray class]] && [copy isEqual:made],
          "for-in over it sees nothing, and its copy is an empty array that is not mutable");

    FBMutablePair *pair = [[FBMutablePair alloc] init];
    NSMutableArray<NSObject *> *typed = pair;
    NSArray<NSObject *> *wider = typed;
    NSArray *pairCopy = [pair copy];
    seen = 0;
    for (NSObject *object in typed) {
        seen += object == [pair objectAtIndex:(NSUInteger)seen];
    }
    CHECK([pair class] == [FBMutablePair class] && [pair isKindOfClass:[NSMutableArray class]] && wider.count == 2 && seen == 2 && [pair hash] == 2
          && [pair isEqual:pairCopy] && [pairCopy isEqual:pair] && ![pair isEqual:made] && ![made isEqual:pair] && pairCopy != pair && ![pairCopy isKindOfClass:[NSMutableArray class]]
          && [pairCopy objectAtIndex:1] == [pair objectAtIndex:1] && [[[FBBareMutableList alloc] init] class] == [FBBareMutableList class],
          "a subclass of NSMutableArray stays of its own class and is an array through the two primitive methods");
}

void FBObjectiveCChecks(void) {
    stringChecks();
    arrayChecks();
    mutableArrayChecks();
}

void FBReach(const char *what) {
    fflush(stdout);
    FBText *text = [[FBText alloc] initWithUnits:pear count:5];
    NSString *copy = [text copy];
    FBList *list = words(3);
    NSArray *listCopy = [list copy];
    unichar units[8];
    uint8_t bytes[8];
    __unsafe_unretained id objects[8];
    if (strcmp(what, "string-index") == 0) {
        (void)[copy characterAtIndex:5];
    } else if (strcmp(what, "empty-string-index") == 0) {
        (void)[[[NSString alloc] init] characterAtIndex:0];
    } else if (strcmp(what, "string-range") == 0) {
        [copy getCharacters:units range:R(3, 3)];
    } else if (strcmp(what, "string-range-location") == 0) {
        [copy getCharacters:units range:R(6, 0)];
    } else if (strcmp(what, "string-range-wrapping") == 0) {
        [copy getCharacters:units range:R(2, ~(NSUInteger)0)];
    } else if (strcmp(what, "string-range-abstract") == 0) {
        [text getCharacters:units range:R(3, 3)];
    } else if (strcmp(what, "string-range-abstract-wrapping") == 0) {
        [text getCharacters:units range:R(2, ~(NSUInteger)0)];
    } else if (strcmp(what, "string-bare-length") == 0) {
        (void)[[[FBBareString alloc] init] length];
    } else if (strcmp(what, "string-bare-character") == 0) {
        (void)[[[FBBareString alloc] init] characterAtIndex:0];
    } else if (strcmp(what, "string-encoding") == 0) {
        (void)[text getBytes:bytes maxLength:8 usedLength:NULL encoding:UTF16 options:0 range:R(0, 1) remainingRange:NULL];
    } else if (strcmp(what, "string-options") == 0) {
        (void)[text getBytes:bytes maxLength:8 usedLength:NULL encoding:UTF8 options:1 range:R(0, 1) remainingRange:NULL];
    } else if (strcmp(what, "string-bytes-range") == 0) {
        (void)[text getBytes:bytes maxLength:8 usedLength:NULL encoding:UTF8 options:0 range:R(5, 1) remainingRange:NULL];
    } else if (strcmp(what, "string-compare-options") == 0) {
        (void)[text compare:copy options:0 range:R(0, 5) locale:nil];
    } else if (strcmp(what, "string-compare-locale") == 0) {
        (void)[text compare:copy options:Literal range:R(0, 5) locale:[[NSObject alloc] init]];
    } else if (strcmp(what, "string-compare-range") == 0) {
        (void)[text compare:copy options:Literal range:R(0, 6) locale:nil];
    } else if (strcmp(what, "array-index") == 0) {
        (void)[listCopy objectAtIndex:3];
    } else if (strcmp(what, "empty-array-index") == 0) {
        (void)[[[NSArray alloc] init] objectAtIndex:0];
    } else if (strcmp(what, "array-bare-count") == 0) {
        (void)[[[FBBareList alloc] init] count];
    } else if (strcmp(what, "array-bare-object") == 0) {
        (void)[[[FBBareList alloc] init] objectAtIndex:0];
    } else if (strcmp(what, "array-range") == 0) {
        [listCopy getObjects:objects range:R(2, 2)];
    } else if (strcmp(what, "array-range-abstract") == 0) {
        [list getObjects:objects range:R(2, 2)];
    } else if (strcmp(what, "array-range-wrapping") == 0) {
        [list getObjects:objects range:R(1, ~(NSUInteger)0)];
    } else if (strcmp(what, "array-hash") == 0) {
        (void)[list hash];
    } else if (strcmp(what, "array-copy-hash") == 0) {
        (void)[listCopy hash];
    } else if (strcmp(what, "mutable-array-index") == 0) {
        (void)[[[NSMutableArray alloc] init] objectAtIndex:0];
    } else if (strcmp(what, "mutable-array-bare-count") == 0) {
        (void)[[[FBBareMutableList alloc] init] count];
    } else if (strcmp(what, "mutable-array-bare-hash") == 0) {
        (void)[[[FBBareMutableList alloc] init] hash];
    } else if (strcmp(what, "mutable-array-capacity") == 0) {
        (void)[[NSMutableArray alloc] initWithCapacity:4];
    } else if (strcmp(what, "mutable-array-capacity-zero") == 0) {
        (void)[[NSMutableArray alloc] initWithCapacity:0];
    } else if (strcmp(what, "mutable-array-add") == 0) {
        [[[NSMutableArray alloc] init] addObject:text];
    } else if (strcmp(what, "mutable-array-insert") == 0) {
        [[[NSMutableArray alloc] init] insertObject:text atIndex:0];
    } else if (strcmp(what, "mutable-array-remove-last") == 0) {
        [[[NSMutableArray alloc] init] removeLastObject];
    } else if (strcmp(what, "mutable-array-remove") == 0) {
        [[[NSMutableArray alloc] init] removeObjectAtIndex:0];
    } else if (strcmp(what, "mutable-array-replace") == 0) {
        [[[NSMutableArray alloc] init] replaceObjectAtIndex:0 withObject:text];
    } else if (strcmp(what, "mutable-array-subclass-add") == 0) {
        [[[FBMutablePair alloc] init] addObject:text];
    } else if (strcmp(what, "array-type-id") == 0) {
        (void)CFGetTypeID(listCopy);
    } else if (strcmp(what, "object-type-id") == 0) {
        (void)CFGetTypeID([[NSObject alloc] init]);
    }
    printf("returned from %s\n", what);
    fflush(stdout);
    exit(0);
}
