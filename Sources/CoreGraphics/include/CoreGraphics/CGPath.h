// SPDX-License-Identifier: Apache-2.0
#ifndef NASHI_CGPATH_H
#define NASHI_CGPATH_H

#include <stdint.h>
#include "CGGeometry.h"

// Open signed raw value domain and point storage from the CGPath memo U1–U3;
// CGPath/element_raw_values records a successful round trip for unknown values.
typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGPathElementType : int32_t {
    CGPathElementMoveToPoint __attribute__((swift_name("CGPathElementType.moveToPoint"))) = 0,
    CGPathElementAddLineToPoint __attribute__((swift_name("CGPathElementType.addLineToPoint"))) = 1,
    CGPathElementAddQuadCurveToPoint __attribute__((swift_name("CGPathElementType.addQuadCurveToPoint"))) = 2,
    CGPathElementAddCurveToPoint __attribute__((swift_name("CGPathElementType.addCurveToPoint"))) = 3,
    CGPathElementCloseSubpath __attribute__((swift_name("CGPathElementType.closeSubpath"))) = 4,
} CGPathElementType;

typedef struct CGPathElement {
    CGPathElementType type;
    CGPoint * _Nonnull points;
} CGPathElement;

typedef void (*CGPathApplierFunction)(void * _Nullable, const CGPathElement * _Nonnull);

#endif
