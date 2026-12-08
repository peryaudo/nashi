// SPDX-License-Identifier: Apache-2.0
// The abstract class Formatter, from https://developer.apple.com/documentation/foundation/formatter
// and https://developer.apple.com/documentation/foundation/formatter/init(coder:)
// (docs/spec/Foundation/ISO8601DateFormatter.md, "Declarations"). Only the class, its
// initializers and NSCopying are declared; the members that turn values into text and back,
// Formatter.Context and Formatter.UnitStyle wait for Foundation/DateFormatter.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSFormatter)
open class Formatter: NSObject, NSCopying, NSCoding {
    public override init() {
        nashiUnimplemented("Formatter.init()")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Formatter.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("Formatter.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("Formatter.copy(with:)")
    }
}
