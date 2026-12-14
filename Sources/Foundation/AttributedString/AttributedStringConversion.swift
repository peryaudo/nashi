// SPDX-License-Identifier: Apache-2.0
// The bridge between `AttributedString` and `NSAttributedString`, which swift-foundation builds
// only for Apple's framework (docs/spec/Foundation/AttributedString.md, "Conversion"):
// https://developer.apple.com/documentation/foundation/attributedstring/init(_:)-1fru0
// https://developer.apple.com/documentation/foundation/nsattributedstring/init(_:)
// https://developer.apple.com/documentation/foundation/attributecontainer/init(_:)
// https://developer.apple.com/documentation/swift/dictionary/init(_:)-6rac8
// https://developer.apple.com/documentation/swift/range/init(_:in:)-24465
// https://developer.apple.com/documentation/foundation/objectivecconvertibleattributedstringkey

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public protocol ObjectiveCConvertibleAttributedStringKey: AttributedStringKey {
    associatedtype ObjectiveCValue: NSObject

    static func objectiveCValue(for value: Value) throws -> ObjectiveCValue

    static func value(for object: ObjectiveCValue) throws -> Value
}

extension AttributedString {
    public init(_ nsStr: NSAttributedString) {
        nashiUnimplemented("AttributedString.init(_:)")
    }

    public init<S: AttributeScope>(_ nsStr: NSAttributedString, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        nashiUnimplemented("AttributedString.init(_:including:)")
    }

    public init<S: AttributeScope>(_ nsStr: NSAttributedString, including scope: S.Type) throws {
        nashiUnimplemented("AttributedString.init(_:including:)")
    }
}

extension NSAttributedString {
    public convenience init(_ attrStr: AttributedString) {
        nashiUnimplemented("NSAttributedString.init(_:)")
    }

    public convenience init<S: AttributeScope>(_ attrStr: AttributedString, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        nashiUnimplemented("NSAttributedString.init(_:including:)")
    }

    public convenience init<S: AttributeScope>(_ attrStr: AttributedString, including scope: S.Type) throws {
        nashiUnimplemented("NSAttributedString.init(_:including:)")
    }
}

extension AttributeContainer {
    public init(_ dictionary: [NSAttributedString.Key: Any]) {
        nashiUnimplemented("AttributeContainer.init(_:)")
    }

    public init<S: AttributeScope>(_ dictionary: [NSAttributedString.Key: Any], including scope: KeyPath<AttributeScopes, S.Type>) throws {
        nashiUnimplemented("AttributeContainer.init(_:including:)")
    }

    public init<S: AttributeScope>(_ dictionary: [NSAttributedString.Key: Any], including scope: S.Type) throws {
        nashiUnimplemented("AttributeContainer.init(_:including:)")
    }
}

extension Dictionary where Key == NSAttributedString.Key, Value == Any {
    public init(_ container: AttributeContainer) {
        nashiUnimplemented("Dictionary.init(_:)")
    }

    public init<S: AttributeScope>(_ container: AttributeContainer, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        nashiUnimplemented("Dictionary.init(_:including:)")
    }

    public init<S: AttributeScope>(_ container: AttributeContainer, including scope: S.Type) throws {
        nashiUnimplemented("Dictionary.init(_:including:)")
    }
}

extension Range where Bound == AttributedString.Index {
    public init?<S: AttributedStringProtocol>(_ range: NSRange, in string: S) {
        nashiUnimplemented("Range.init(_:in:)")
    }
}
