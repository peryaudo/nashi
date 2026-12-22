// SPDX-License-Identifier: Apache-2.0
#ifndef NASHI_CGIMAGE_H
#define NASHI_CGIMAGE_H

#include <stdint.h>
#include <sys/types.h>

// Open raw domains and C callback layouts from the CGImage memo U1–U3, U30.
typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGImageByteOrderInfo : unsigned int {
    CGImageByteOrderInfoOrderDefault __attribute__((swift_name("CGImageByteOrderInfo.orderDefault"))) = 0,
    CGImageByteOrderInfoOrder16Little __attribute__((swift_name("CGImageByteOrderInfo.order16Little"))) = 4096,
    CGImageByteOrderInfoOrder32Little __attribute__((swift_name("CGImageByteOrderInfo.order32Little"))) = 8192,
    CGImageByteOrderInfoOrder16Big __attribute__((swift_name("CGImageByteOrderInfo.order16Big"))) = 12288,
    CGImageByteOrderInfoOrder32Big __attribute__((swift_name("CGImageByteOrderInfo.order32Big"))) = 16384,
    CGImageByteOrderInfoOrderMask __attribute__((swift_name("CGImageByteOrderInfo.orderMask"))) = 28672,
} CGImageByteOrderInfo;

typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGImagePixelFormatInfo : unsigned int {
    CGImagePixelFormatInfoPacked __attribute__((swift_name("CGImagePixelFormatInfo.packed"))) = 0,
    CGImagePixelFormatInfoRGB555 __attribute__((swift_name("CGImagePixelFormatInfo.RGB555"))) = 65536,
    CGImagePixelFormatInfoRGB565 __attribute__((swift_name("CGImagePixelFormatInfo.RGB565"))) = 131072,
    CGImagePixelFormatInfoRGB101010 __attribute__((swift_name("CGImagePixelFormatInfo.RGB101010"))) = 196608,
    CGImagePixelFormatInfoRGBCIF10 __attribute__((swift_name("CGImagePixelFormatInfo.RGBCIF10"))) = 262144,
    CGImagePixelFormatInfoMask __attribute__((swift_name("CGImagePixelFormatInfo.mask"))) = 983040,
} CGImagePixelFormatInfo;

// ImageDrawing memo U1: a C enumeration with the five named values and an open raw domain.
typedef enum __attribute__((enum_extensibility(open), swift_attr("@frozen"))) CGInterpolationQuality : int32_t {
    kCGInterpolationDefault __attribute__((swift_name("CGInterpolationQuality.default"))) = 0,
    kCGInterpolationNone __attribute__((swift_name("CGInterpolationQuality.none"))) = 1,
    kCGInterpolationLow __attribute__((swift_name("CGInterpolationQuality.low"))) = 2,
    kCGInterpolationMedium __attribute__((swift_name("CGInterpolationQuality.medium"))) = 4,
    kCGInterpolationHigh __attribute__((swift_name("CGInterpolationQuality.high"))) = 3,
} CGInterpolationQuality;

typedef void (*CGDataProviderReleaseDataCallback)(void * _Nullable, const void * _Nonnull, size_t);
typedef const void * _Nullable (*CGDataProviderGetBytePointerCallback)(void * _Nullable);
typedef void (*CGDataProviderReleaseBytePointerCallback)(void * _Nullable, const void * _Nonnull);
typedef size_t (*CGDataProviderGetBytesAtPositionCallback)(void * _Nullable, void * _Nonnull, off_t, size_t);
typedef size_t (*CGDataProviderGetBytesCallback)(void * _Nullable, void * _Nonnull, size_t);
typedef off_t (*CGDataProviderSkipForwardCallback)(void * _Nullable, off_t);
typedef void (*CGDataProviderRewindCallback)(void * _Nullable);
typedef void (*CGDataProviderReleaseInfoCallback)(void * _Nullable);

typedef struct CGDataProviderDirectCallbacks {
    uint32_t version;
    CGDataProviderGetBytePointerCallback _Nullable getBytePointer;
    CGDataProviderReleaseBytePointerCallback _Nullable releaseBytePointer;
    CGDataProviderGetBytesAtPositionCallback _Nullable getBytesAtPosition;
    CGDataProviderReleaseInfoCallback _Nullable releaseInfo;
} CGDataProviderDirectCallbacks;

typedef struct CGDataProviderSequentialCallbacks {
    uint32_t version;
    CGDataProviderGetBytesCallback _Nullable getBytes;
    CGDataProviderSkipForwardCallback _Nullable skipForward;
    CGDataProviderRewindCallback _Nullable rewind;
    CGDataProviderReleaseInfoCallback _Nullable releaseInfo;
} CGDataProviderSequentialCallbacks;
#endif
