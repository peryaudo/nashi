// SPDX-License-Identifier: Apache-2.0
// Formatter's conformance to NSCopying (https://developer.apple.com/documentation/foundation/formatter),
// stated here, where Foundation's Objective-C headers declare NSCopying. The class itself lies in
// FoundationEssentials beneath DateFormatter (Sources/Foundation/ValueTypes/Essentials/Formatter.swift).

import ObjectiveC
import FoundationEssentials

extension Formatter: NSCopying {}

// NSCoding.md K5 and NumberFormatter.md [NF]. The class inherits NSCoding
// from Formatter. Its formatting members belong to the NumberFormatter area.
@objc(NSNumberFormatter)
open class NumberFormatter: Formatter, @unchecked Sendable {}
