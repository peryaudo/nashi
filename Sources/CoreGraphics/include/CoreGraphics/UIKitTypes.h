// SPDX-License-Identifier: Apache-2.0

#ifndef NASHI_UIKIT_TYPES_H
#define NASHI_UIKIT_TYPES_H

#include "CGGeometry.h"

typedef struct UIEdgeInsets {
    CGFloat top;
    CGFloat left;
    CGFloat bottom;
    CGFloat right;
} UIEdgeInsets;

// The trait enumerations: imported enumerations take any raw value. The values are the oracle's
// (docs/spec/UIKit/UITraitCollection.md, U12).
typedef enum __attribute__((enum_extensibility(open))) UIUserInterfaceStyle : long {
    UIUserInterfaceStyleUnspecified __attribute__((swift_name("unspecified"))) = 0,
    UIUserInterfaceStyleLight __attribute__((swift_name("light"))) = 1,
    UIUserInterfaceStyleDark __attribute__((swift_name("dark"))) = 2,
} UIUserInterfaceStyle;

typedef enum __attribute__((enum_extensibility(open))) UIUserInterfaceSizeClass : long {
    UIUserInterfaceSizeClassUnspecified __attribute__((swift_name("unspecified"))) = 0,
    UIUserInterfaceSizeClassCompact __attribute__((swift_name("compact"))) = 1,
    UIUserInterfaceSizeClassRegular __attribute__((swift_name("regular"))) = 2,
} UIUserInterfaceSizeClass;

typedef enum __attribute__((enum_extensibility(open))) UIDisplayGamut : long {
    UIDisplayGamutUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIDisplayGamutSRGB __attribute__((swift_name("SRGB"))) = 0,
    UIDisplayGamutP3 __attribute__((swift_name("P3"))) = 1,
} UIDisplayGamut;

typedef enum __attribute__((enum_extensibility(open))) UIUserInterfaceIdiom : long {
    UIUserInterfaceIdiomUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIUserInterfaceIdiomPhone __attribute__((swift_name("phone"))) = 0,
    UIUserInterfaceIdiomPad __attribute__((swift_name("pad"))) = 1,
    UIUserInterfaceIdiomTV __attribute__((swift_name("tv"))) = 2,
    UIUserInterfaceIdiomCarPlay __attribute__((swift_name("carPlay"))) = 3,
    UIUserInterfaceIdiomMac __attribute__((swift_name("mac"))) = 5,
    UIUserInterfaceIdiomVision __attribute__((swift_name("vision"))) = 6,
} UIUserInterfaceIdiom;

typedef enum __attribute__((enum_extensibility(open))) UIUserInterfaceLevel : long {
    UIUserInterfaceLevelUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIUserInterfaceLevelBase __attribute__((swift_name("base"))) = 0,
    UIUserInterfaceLevelElevated __attribute__((swift_name("elevated"))) = 1,
} UIUserInterfaceLevel;

typedef enum __attribute__((enum_extensibility(open))) UITraitEnvironmentLayoutDirection : long {
    UITraitEnvironmentLayoutDirectionUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UITraitEnvironmentLayoutDirectionLeftToRight __attribute__((swift_name("leftToRight"))) = 0,
    UITraitEnvironmentLayoutDirectionRightToLeft __attribute__((swift_name("rightToLeft"))) = 1,
} UITraitEnvironmentLayoutDirection;

typedef enum __attribute__((enum_extensibility(open))) UIAccessibilityContrast : long {
    UIAccessibilityContrastUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIAccessibilityContrastNormal __attribute__((swift_name("normal"))) = 0,
    UIAccessibilityContrastHigh __attribute__((swift_name("high"))) = 1,
} UIAccessibilityContrast;

typedef enum __attribute__((enum_extensibility(open))) UILegibilityWeight : long {
    UILegibilityWeightUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UILegibilityWeightRegular __attribute__((swift_name("regular"))) = 0,
    UILegibilityWeightBold __attribute__((swift_name("bold"))) = 1,
} UILegibilityWeight;

typedef enum __attribute__((enum_extensibility(open))) UIUserInterfaceActiveAppearance : long {
    UIUserInterfaceActiveAppearanceUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIUserInterfaceActiveAppearanceInactive __attribute__((swift_name("inactive"))) = 0,
    UIUserInterfaceActiveAppearanceActive __attribute__((swift_name("active"))) = 1,
} UIUserInterfaceActiveAppearance;

typedef enum __attribute__((enum_extensibility(open))) UINSToolbarItemPresentationSize : long {
    UINSToolbarItemPresentationSizeUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UINSToolbarItemPresentationSizeRegular __attribute__((swift_name("regular"))) = 0,
    UINSToolbarItemPresentationSizeSmall __attribute__((swift_name("small"))) = 1,
    UINSToolbarItemPresentationSizeLarge __attribute__((swift_name("large"))) = 3,
} UINSToolbarItemPresentationSize;

typedef enum __attribute__((enum_extensibility(open))) UIHDRHeadroomUsageLimit : long {
    UIHDRHeadroomUsageLimitUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UIHDRHeadroomUsageLimitActive __attribute__((swift_name("active"))) = 0,
    UIHDRHeadroomUsageLimitInactive __attribute__((swift_name("inactive"))) = 1,
} UIHDRHeadroomUsageLimit;

typedef enum __attribute__((enum_extensibility(open))) UIForceTouchCapability : long {
    UIForceTouchCapabilityUnknown __attribute__((swift_name("unknown"))) = 0,
    UIForceTouchCapabilityUnavailable __attribute__((swift_name("unavailable"))) = 1,
    UIForceTouchCapabilityAvailable __attribute__((swift_name("available"))) = 2,
} UIForceTouchCapability;

typedef enum __attribute__((enum_extensibility(open))) UIListEnvironment : long {
    UIListEnvironmentUnspecified __attribute__((swift_name("unspecified"))) = 0,
    UIListEnvironmentNone __attribute__((swift_name("none"))) = 1,
    UIListEnvironmentPlain __attribute__((swift_name("plain"))) = 2,
    UIListEnvironmentGrouped __attribute__((swift_name("grouped"))) = 3,
    UIListEnvironmentInsetGrouped __attribute__((swift_name("insetGrouped"))) = 4,
    UIListEnvironmentSidebar __attribute__((swift_name("sidebar"))) = 5,
    UIListEnvironmentSidebarPlain __attribute__((swift_name("sidebarPlain"))) = 6,
} UIListEnvironment;

typedef enum __attribute__((enum_extensibility(open))) UISceneCaptureState : long {
    UISceneCaptureStateUnspecified __attribute__((swift_name("unspecified"))) = -1,
    UISceneCaptureStateInactive __attribute__((swift_name("inactive"))) = 0,
    UISceneCaptureStateActive __attribute__((swift_name("active"))) = 1,
} UISceneCaptureState;

#endif
