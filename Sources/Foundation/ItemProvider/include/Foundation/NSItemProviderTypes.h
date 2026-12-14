// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSItemProvider.md U-R1 and U-R3.

#ifndef _FOUNDATION_NSITEMPROVIDERTYPES_H_
#define _FOUNDATION_NSITEMPROVIDERTYPES_H_

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open))) NSItemProviderRepresentationVisibility : NSInteger NSItemProviderRepresentationVisibility;
enum NSItemProviderRepresentationVisibility : NSInteger {
    NSItemProviderRepresentationVisibilityAll __attribute__((swift_name("all"))) = 0,
    NSItemProviderRepresentationVisibilityTeam __attribute__((swift_name("team"))) = 1,
    NSItemProviderRepresentationVisibilityGroup __attribute__((availability(ios, unavailable), swift_name("group"))) = 2,
    NSItemProviderRepresentationVisibilityOwnProcess __attribute__((swift_name("ownProcess"))) = 3,
};

typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSItemProviderFileOptions : NSInteger NSItemProviderFileOptions;
enum NSItemProviderFileOptions : NSInteger {
    NSItemProviderFileOptionOpenInPlace __attribute__((swift_name("openInPlace"))) = 1,
};

#endif
