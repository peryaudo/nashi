// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsswappedfloat
// https://developer.apple.com/documentation/foundation/nsswappeddouble
// Field layout and imported Swift names: docs/spec/Foundation/ByteOrder.md.

#ifndef _FOUNDATION_NSBYTEORDER_H_
#define _FOUNDATION_NSBYTEORDER_H_

#include <stdint.h>

typedef struct {
    uint32_t v;
} NSSwappedFloat;

typedef struct {
    uint64_t v;
} NSSwappedDouble;

#endif
