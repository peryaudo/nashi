// SPDX-License-Identifier: Apache-2.0

#ifndef NASHI_CGGEOMETRY_H
#define NASHI_CGGEOMETRY_H

typedef double CGFloat;

typedef struct CGPoint {
    CGFloat x;
    CGFloat y;
} CGPoint;

typedef struct CGSize {
    CGFloat width;
    CGFloat height;
} CGSize;

typedef struct CGVector {
    CGFloat dx;
    CGFloat dy;
} CGVector;

typedef struct CGRect {
    CGPoint origin;
    CGSize size;
} CGRect;

typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGRectEdge : unsigned int {
    CGRectMinXEdge = 0,
    CGRectMinYEdge = 1,
    CGRectMaxXEdge = 2,
    CGRectMaxYEdge = 3
} CGRectEdge;

#endif
