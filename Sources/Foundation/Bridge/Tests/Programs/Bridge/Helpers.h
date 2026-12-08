// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Bridge: the bridging header of main.swift and
// the header of bridge.m and manual.m. Everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

void FBCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long FBChecks(void);
#define CHECK(holds, what) FBCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

// A string that is known to Foundation by the two primitive methods alone: it holds the UTF-16
// code units it was made from, and counts how often it is copied.
@interface FBText : NSString
- (nonnull instancetype)initWithUnits:(nonnull const unichar *)units count:(NSUInteger)count;
// Replaces one code unit: the string is mutable.
- (void)setUnit:(unichar)unit atIndex:(NSUInteger)index;
@end

// An array that is known to Foundation by the two primitive methods alone.
@interface FBList : NSArray
- (nonnull instancetype)initWithItems:(const id _Nonnull __unsafe_unretained [_Nonnull])items count:(NSUInteger)count;
// Replaces one element: the array is mutable.
- (void)setItem:(nonnull id)item atIndex:(NSUInteger)index;
// How often the primitive method objectAtIndex: was called.
@property (nonatomic, readonly) long reads;
@end

// Subclasses that override no primitive method.
@interface FBBareString : NSString
@end
@interface FBBareList : NSArray
@end
@interface FBBareMutableList : NSMutableArray
@end

// A mutable array that is known to Foundation by the two primitive methods of NSArray alone:
// two objects of its own.
@interface FBMutablePair : NSMutableArray
@end

// Strings and arrays made in Objective-C, as Swift imports them: String, [String], [Any].
NSString * _Nonnull FBMakeText(const unichar * _Nonnull units, long count);
NSString * _Nullable FBNoText(void);
NSString * _Nonnull FBNoTextAgainstItsDeclaration(void);
NSArray<NSString *> * _Nonnull FBMakeWords(long count);
NSArray * _Nonnull FBMakeMixed(void);
NSArray<NSString *> * _Nonnull FBNoWordsAgainstTheirDeclaration(void);
// The same objects without a conversion.
id _Nonnull FBTextObject(const unichar * _Nonnull units, long count);
id _Nonnull FBWordsObject(long count);
id _Nonnull FBMixedObject(void);

// What Objective-C sees of a String and of an Array that Swift hands it.
long FBLength(NSString * _Nonnull string);
long FBUnit(NSString * _Nonnull string, long index);
// The sum of the code units, read with getCharacters:range: over the whole string.
long FBUnitSum(NSString * _Nonnull string);
BOOL FBIsString(id _Nonnull object);
BOOL FBIsArray(id _Nonnull object);
BOOL FBEqual(id _Nonnull left, id _Nullable right);
const char * _Nonnull FBClassName(id _Nonnull object);
long FBCount(NSArray * _Nonnull array);
// The sum of the lengths of the strings of an array, read by objectAtIndex: and by for-in.
long FBLengthsByIndex(NSArray<NSString *> * _Nonnull words);
long FBLengthsByEnumeration(NSArray<NSString *> * _Nonnull words);
id _Nonnull FBObjectAt(NSArray * _Nonnull array, long index);
id _Nonnull FBCopy(id _Nonnull object);
// Hands the value back through Objective-C: a String as the NSString it became and back.
NSString * _Nonnull FBSameText(NSString * _Nonnull string);
NSArray * _Nonnull FBSameArray(NSArray * _Nonnull array);

// The type numbers of CoreFoundation that the Swift standard library finds in the process.
unsigned long CFStringGetTypeID(void);
unsigned long CFGetTypeID(id _Nonnull object);

void FBObjectiveCChecks(void);
void FBManualChecks(void);

// Each ends the process: the member named is unimplemented.
void FBReach(const char * _Nonnull what);
