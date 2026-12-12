// SPDX-License-Identifier: Apache-2.0
// The abstract class Formatter, from https://developer.apple.com/documentation/foundation/formatter
// and https://developer.apple.com/documentation/foundation/formatter/init(coder:)
// (docs/spec/Foundation/ISO8601DateFormatter.md, "Declarations"). Only the class, its
// initializers, string(for:) and the members of NSCoding and NSCopying are declared here, and
// Formatter.Context in FormatterContext.swift of ThirdParty/swift-corelibs-foundation.
//
// Compiled into FoundationEssentials, beneath DateFormatter, the payload of
// JSONEncoder.DateEncodingStrategy.formatted(_:) (docs/spec/Foundation/JSONEncoder.md,
// "Implementation on the target"). NSCopying is declared by Foundation's Objective-C headers, so
// Foundation states the conformance (Sources/Foundation/Formatter/Formatter.swift).

import ObjectiveC
internal import NashiRuntime

@objc(NSFormatter)
open class Formatter: NSObject, NSCoding {
    public override init() {
        super.init()
    }

    // https://developer.apple.com/documentation/foundation/formatter/string(for:)
    open func string(for obj: Any?) -> String? {
        nashiUnimplemented("Formatter.string(for:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("Formatter.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        nashiUnimplemented("Formatter.encode(with:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("Formatter.copy(with:)")
    }
}
