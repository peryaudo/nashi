// SPDX-License-Identifier: Apache-2.0
// What the two files that hold the storage of strings (Bridge/NSString.m and
// String/NSMutableString.m) share. Nothing here is part of the module's interface.

#ifndef NASHI_FOUNDATION_STRING_STORAGE_H
#define NASHI_FOUNDATION_STRING_STORAGE_H

#import <Foundation/NSString.h>

// A new immutable string with these code units, owned by the caller.
__attribute__((visibility("hidden"))) extern NSString * _Nonnull _NashiStringCreate(const unichar * _Nullable characters, NSUInteger length);
// The same, as an instance of the short class whatever the text is.
__attribute__((visibility("hidden"))) extern NSString * _Nonnull _NashiShortStringCreate(const unichar * _Nullable characters, NSUInteger length);
// Gives a string that can be changed these code units as its content; NO for any other object.
__attribute__((visibility("hidden"))) extern BOOL _NashiStringFill(NSString * _Nonnull string, const unichar * _Nullable characters, NSUInteger length);

#endif
