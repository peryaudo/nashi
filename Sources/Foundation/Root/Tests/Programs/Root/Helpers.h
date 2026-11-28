// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Root: the bridging header of main.swift and the
// header of root.m. Everything of Foundation comes through its one header.

#import <Foundation/Foundation.h>

void FRCheck(int holds, const char * _Nonnull what, const char * _Nonnull file, int line);
long FRChecks(void);
#define CHECK(holds, what) FRCheck((holds) ? 1 : 0, what, __FILE_NAME__, __LINE__)

typedef struct {
    double x, y, width, height;
    long tag;
} FRBox;

// A class that copies itself, written in Objective-C.
@interface FRNote : NSObject <NSCopying, NSMutableCopying>
@property (nonatomic) long number;
@property (nonatomic) BOOL mutableKind;
@end

// The methods a forwarded message may be: integer and floating-point arguments in registers
// and on the stack, a result in registers and a result in memory.
@protocol FRArithmetic
- (long)sum:(long)a :(long)b :(long)c :(long)d :(long)e :(long)f :(long)g :(long)h :(long)i;
- (double)mix:(double)a :(long)b :(double)c :(double)d :(double)e :(double)f :(double)g :(double)h :(double)i :(double)j;
- (FRBox)boxWithTag:(long)tag scale:(double)scale;
@end

@interface FRCalculator : NSObject <FRArithmetic>
@end

// Answers no message of FRArithmetic itself and names `target` for every one of them.
@interface FRProxy : NSObject
@property (nonatomic, strong, nullable) id target;
@end

void FRObjectiveCChecks(void);
long FRSendSum(id _Nonnull receiver);
double FRSendMix(id _Nonnull receiver);
FRBox FRSendBox(id _Nonnull receiver);

// Each ends the process: the member named is unimplemented, or the selector unrecognized.
void FRReach(const char * _Nonnull what);
