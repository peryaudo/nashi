// SPDX-License-Identifier: Apache-2.0
#ifndef NASHI_CGIMAGESOURCE_H
#define NASHI_CGIMAGESOURCE_H

// Raw values and representation from ImageSource memo U2 and U4.
typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGImageSourceStatus : int {
    kCGImageStatusUnexpectedEOF __attribute__((swift_name("CGImageSourceStatus.statusUnexpectedEOF"))) = -5,
    kCGImageStatusInvalidData __attribute__((swift_name("CGImageSourceStatus.statusInvalidData"))) = -4,
    kCGImageStatusUnknownType __attribute__((swift_name("CGImageSourceStatus.statusUnknownType"))) = -3,
    kCGImageStatusReadingHeader __attribute__((swift_name("CGImageSourceStatus.statusReadingHeader"))) = -2,
    kCGImageStatusIncomplete __attribute__((swift_name("CGImageSourceStatus.statusIncomplete"))) = -1,
    kCGImageStatusComplete __attribute__((swift_name("CGImageSourceStatus.statusComplete"))) = 0
} CGImageSourceStatus;

typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGImagePropertyOrientation : unsigned int {
    kCGImagePropertyOrientationUp __attribute__((swift_name("CGImagePropertyOrientation.up"))) = 1,
    kCGImagePropertyOrientationUpMirrored __attribute__((swift_name("CGImagePropertyOrientation.upMirrored"))) = 2,
    kCGImagePropertyOrientationDown __attribute__((swift_name("CGImagePropertyOrientation.down"))) = 3,
    kCGImagePropertyOrientationDownMirrored __attribute__((swift_name("CGImagePropertyOrientation.downMirrored"))) = 4,
    kCGImagePropertyOrientationLeftMirrored __attribute__((swift_name("CGImagePropertyOrientation.leftMirrored"))) = 5,
    kCGImagePropertyOrientationRight __attribute__((swift_name("CGImagePropertyOrientation.right"))) = 6,
    kCGImagePropertyOrientationRightMirrored __attribute__((swift_name("CGImagePropertyOrientation.rightMirrored"))) = 7,
    kCGImagePropertyOrientationLeft __attribute__((swift_name("CGImagePropertyOrientation.left"))) = 8
} CGImagePropertyOrientation;
#endif
