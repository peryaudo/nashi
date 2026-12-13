// SPDX-License-Identifier: Apache-2.0
// Keep the literal in its original storage until Swift has inspected its class
// (docs/spec/Foundation/BlockClasses.md, D4 and D6).

#import "Helpers.h"

static int (^const globalBlock)(void) = ^{ return 0; };

BOOL FRInspectBlock(BOOL capturing, void (^inspect)(Class)) {
    int (^literal)(void) = capturing ? ^{ return (int)capturing; } : globalBlock;
    inspect([literal class]);
    id copy = [literal copy];
    inspect([copy class]);
    BOOL same = copy == literal;
    [copy release];
    return same;
}
