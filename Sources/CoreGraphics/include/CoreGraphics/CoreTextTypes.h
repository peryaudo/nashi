// SPDX-License-Identifier: Apache-2.0

#ifndef NASHI_CORE_TEXT_TYPES_H
#define NASHI_CORE_TEXT_TYPES_H

#include <stdint.h>

// Open, so that any raw value is accepted: docs/spec/CoreText/FontMetrics.md U21.
typedef enum __attribute__((enum_extensibility(open))) CTFontOrientation : uint32_t {
    kCTFontOrientationDefault __attribute__((swift_name("default"))) = 0,
    kCTFontOrientationHorizontal __attribute__((swift_name("horizontal"))) = 1,
    kCTFontOrientationVertical __attribute__((swift_name("vertical"))) = 2,
    kCTFontDefaultOrientation __attribute__((deprecated, swift_name("kCTFontDefaultOrientation"))) = 0,
    kCTFontHorizontalOrientation __attribute__((deprecated, swift_name("kCTFontHorizontalOrientation"))) = 1,
    kCTFontVerticalOrientation __attribute__((deprecated, swift_name("kCTFontVerticalOrientation"))) = 2
} CTFontOrientation;

#endif
