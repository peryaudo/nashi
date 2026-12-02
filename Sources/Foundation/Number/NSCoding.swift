// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscoding and
// https://developer.apple.com/documentation/foundation/nssecurecoding: the two protocols as
// names, so that a class can state that it conforms. Their requirements name the coder class
// and are not declared until the archivers are (docs/spec/Foundation/NSNumber.md, "What Nashi
// declares").

public protocol NSCoding {}

public protocol NSSecureCoding: NSCoding {}
