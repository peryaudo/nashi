// SPDX-License-Identifier: Apache-2.0
// Nashi: the five option sets of NSData as the C types iOS declares them, so that Data's
// aliases name the same imported types there and here (__C.NSDataReadingOptions and the
// others). The constants and their Swift names are those of
// https://developer.apple.com/documentation/foundation/nsdata/readingoptions,
// .../writingoptions, .../base64encodingoptions, .../base64decodingoptions and
// .../searchoptions; the raw values are those of swift-foundation's own structs.

#ifndef _NASHI_DATA_OPTIONS_H_
#define _NASHI_DATA_OPTIONS_H_

#define _NASHI_DATA_OPTIONS(_name) \
    typedef enum __attribute__((flag_enum, enum_extensibility(open))) _name : unsigned long _name; \
    enum _name : unsigned long

_NASHI_DATA_OPTIONS(NSDataReadingOptions) {
    NSDataReadingMappedIfSafe __attribute__((swift_name("mappedIfSafe"))) = 1UL << 0,
    NSDataReadingUncached __attribute__((swift_name("uncached"))) = 1UL << 1,
    NSDataReadingMappedAlways __attribute__((swift_name("alwaysMapped"))) = 1UL << 3,
};

_NASHI_DATA_OPTIONS(NSDataWritingOptions) {
    NSDataWritingAtomic __attribute__((swift_name("atomic"))) = 1UL << 0,
    NSDataWritingWithoutOverwriting __attribute__((swift_name("withoutOverwriting"))) = 1UL << 1,
    NSDataWritingFileProtectionNone __attribute__((swift_name("noFileProtection"))) = 0x10000000UL,
    NSDataWritingFileProtectionComplete __attribute__((swift_name("completeFileProtection"))) = 0x20000000UL,
    NSDataWritingFileProtectionCompleteUnlessOpen __attribute__((swift_name("completeFileProtectionUnlessOpen"))) = 0x30000000UL,
    NSDataWritingFileProtectionCompleteUntilFirstUserAuthentication
        __attribute__((swift_name("completeFileProtectionUntilFirstUserAuthentication"))) = 0x40000000UL,
    NSDataWritingFileProtectionMask __attribute__((swift_name("fileProtectionMask"))) = 0xf0000000UL,
};

_NASHI_DATA_OPTIONS(NSDataBase64EncodingOptions) {
    NSDataBase64Encoding64CharacterLineLength __attribute__((swift_name("lineLength64Characters"))) = 1UL << 0,
    NSDataBase64Encoding76CharacterLineLength __attribute__((swift_name("lineLength76Characters"))) = 1UL << 1,
    NSDataBase64EncodingEndLineWithCarriageReturn __attribute__((swift_name("endLineWithCarriageReturn"))) = 1UL << 4,
    NSDataBase64EncodingEndLineWithLineFeed __attribute__((swift_name("endLineWithLineFeed"))) = 1UL << 5,
};

_NASHI_DATA_OPTIONS(NSDataBase64DecodingOptions) {
    NSDataBase64DecodingIgnoreUnknownCharacters __attribute__((swift_name("ignoreUnknownCharacters"))) = 1UL << 0,
};

_NASHI_DATA_OPTIONS(NSDataSearchOptions) {
    NSDataSearchBackwards __attribute__((swift_name("backwards"))) = 1UL << 0,
    NSDataSearchAnchored __attribute__((swift_name("anchored"))) = 1UL << 1,
};

#endif
