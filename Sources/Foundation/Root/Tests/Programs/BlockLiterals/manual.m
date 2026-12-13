// SPDX-License-Identifier: Apache-2.0
// Keep the literal in its original storage until Swift has inspected its class
// (docs/spec/Foundation/BlockClasses.md, D4 and D6).

#import "Helpers.h"

static int (^const globalBlock)(void) = ^{ return 0; };

BOOL FRInspectBlock(BOOL capturing, void (^inspect)(Class, NSObject *)) {
    int (^literal)(void) = capturing ? ^{ return (int)capturing; } : globalBlock;
    inspect([literal class], (NSObject *)literal);
    id copy = [literal copy];
    inspect([copy class], copy);
    BOOL same = copy == literal;
    [copy release];
    return same;
}
