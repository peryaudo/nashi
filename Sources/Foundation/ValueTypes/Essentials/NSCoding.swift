// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscoding and
// https://developer.apple.com/documentation/foundation/nssecurecoding: the two protocols as
// names, so that a class can state that it conforms. Both are Objective-C protocols: only a
// class conforms, and the runtime knows the conformance. Their requirements are not declared
// until the archivers are (docs/spec/Foundation/NSNumber.md, "What Nashi declares").
// https://developer.apple.com/documentation/foundation/nscoder: the coder class as a name, so
// that a class can declare `init(coder:)`; none of its members is declared until the archivers
// are (Foundation/NSCoding).
// Compiled into FoundationEssentials, beneath Formatter, which declares `init(coder:)`
// (Sources/Foundation/ValueTypes/Essentials/Formatter.swift).

import ObjectiveC

@objc public protocol NSCoding {}

@objc public protocol NSSecureCoding: NSCoding {}

@objc(NSCoder)
open class NSCoder: NSObject {}
