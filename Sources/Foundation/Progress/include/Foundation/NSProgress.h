// SPDX-License-Identifier: Apache-2.0
// The three string types of progress objects (docs/spec/Foundation/Progress.md), declared from
// https://developer.apple.com/documentation/foundation/progresskind,
// https://developer.apple.com/documentation/foundation/progressuserinfokey and
// https://developer.apple.com/documentation/foundation/progress/fileoperationkind-swift.struct,
// whose Objective-C sides give them as type definitions of NSString.
//
// The class itself is written in Swift (Sources/Foundation/Progress/Progress.swift), and a C
// header cannot place a type inside a Swift class: the kind of file operation has a private Swift
// spelling here, and `Progress.FileOperationKind` names it in Progress.swift.

#ifndef _FOUNDATION_NSPROGRESS_H_
#define _FOUNDATION_NSPROGRESS_H_

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>

#if defined(__OBJC__)

typedef NSString *NSProgressKind __attribute__((swift_newtype(struct))) __attribute__((swift_name("ProgressKind")));

typedef NSString *NSProgressUserInfoKey __attribute__((swift_newtype(struct))) __attribute__((swift_name("ProgressUserInfoKey")));

typedef NSString *NSProgressFileOperationKind __attribute__((swift_newtype(struct))) __attribute__((swift_private));

#endif

#endif
