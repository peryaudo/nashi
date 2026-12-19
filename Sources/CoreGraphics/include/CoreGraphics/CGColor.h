// SPDX-License-Identifier: Apache-2.0

#ifndef NASHI_CGCOLOR_H
#define NASHI_CGCOLOR_H

// Core Foundation reference types (CGColor memo, What Apple's open source says).
typedef struct __attribute__((objc_bridge(id))) NashiCGColor *CGColorRef;
typedef struct __attribute__((objc_bridge(id))) NashiCGColorSpace *CGColorSpaceRef;

// Raw values and signed representation: CGColor memo, oracle answers U2–U5.
typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGColorSpaceModel : int {
    CGColorSpaceModelUnknown = -1,
    CGColorSpaceModelMonochrome = 0,
    CGColorSpaceModelRGB __attribute__((swift_name("CGColorSpaceModel.rgb"))) = 1,
    CGColorSpaceModelCMYK __attribute__((swift_name("CGColorSpaceModel.cmyk"))) = 2,
    CGColorSpaceModelLab = 3,
    CGColorSpaceModelDeviceN = 4,
    CGColorSpaceModelIndexed = 5,
    CGColorSpaceModelPattern = 6,
    CGColorSpaceModelXYZ __attribute__((swift_name("CGColorSpaceModel.XYZ"))) = 7
} CGColorSpaceModel;

typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGColorRenderingIntent : int {
    CGColorRenderingIntentDefaultIntent = 0,
    CGColorRenderingIntentAbsoluteColorimetric = 1,
    CGColorRenderingIntentRelativeColorimetric = 2,
    CGColorRenderingIntentPerceptual = 3,
    CGColorRenderingIntentSaturation = 4
} CGColorRenderingIntent;

#endif
