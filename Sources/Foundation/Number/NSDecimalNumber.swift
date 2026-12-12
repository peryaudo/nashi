// SPDX-License-Identifier: Apache-2.0
// The class NSDecimalNumber, a subclass of NSNumber, from
// https://developer.apple.com/documentation/foundation/nsdecimalnumber. Only the class is declared:
// it is the type a NumberFormatter that generates decimal numbers answers with
// (docs/spec/Foundation/NumberFormatter.md, "Scope"); its own members belong to an area of their own.

import ObjectiveC

@objc(NSDecimalNumber)
open class NSDecimalNumber: NSNumber, @unchecked Sendable {}
