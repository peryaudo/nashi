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
@_spi(NashiAttributedString) import FoundationEssentials

public protocol ObjectiveCConvertibleAttributedStringKey: AttributedStringKey {
    associatedtype ObjectiveCValue: NSObject

    static func objectiveCValue(for value: Value) throws -> ObjectiveCValue

    static func value(for object: ObjectiveCValue) throws -> Value
}


private typealias AttributeKeyTable = [String: any AttributedStringKey.Type]
private typealias FoundationAttributes = AttributeScopes.FoundationAttributes

private let foundationAttributeKeys = FoundationAttributes.nashiAttributeKeyTypes()
// The scoped conversion reports the Cocoa coder-invalid-value error (U21).
private let invalidAttributeValue = CocoaError.Code(rawValue: 4866)

private extension ObjectiveCConvertibleAttributedStringKey {
    static func bridgedValue(_ object: Any) throws -> Any {
        guard let object = object as? ObjectiveCValue else {
            throw CocoaError(invalidAttributeValue)
        }
        return try value(for: object)
    }

    static func bridgedObject(_ value: Any) throws -> Any {
        guard let value = value as? Value else {
            throw CocoaError(invalidAttributeValue)
        }
        return try objectiveCValue(for: value)
    }
}

private extension AttributedStringKey {
    static func read(_ object: Any, into container: inout AttributeContainer) throws {
        let value: Any
        if let key = Self.self as? any ObjectiveCConvertibleAttributedStringKey.Type {
            value = try key.bridgedValue(object)
        } else if Self.self == FoundationAttributes.LinkAttribute.self,
                  let text = object as? String, let url = URL(string: text) {
            // Link accepts a URL string as well as a URL (OSS and u21).
            value = url
        } else {
            value = object
        }
        guard let typed = value as? Value else {
            throw CocoaError(invalidAttributeValue)
        }
        container[nashiKey: Self.self] = typed
    }

    static func write(_ container: AttributeContainer) throws -> Any? {
        guard let value = container[nashiKey: Self.self] else { return nil }
        if let key = Self.self as? any ObjectiveCConvertibleAttributedStringKey.Type {
            return try key.bridgedObject(value)
        }
        if let value = value as? URL { return NSURL(value: value) }
        if let value = value as? String { return value as NSString }
        if let value = value as? Int { return NSNumber(value: value) }
        return value as AnyObject
    }
}

extension AttributedString {
    public init(_ nsStr: NSAttributedString) {
        try! self.init(nsStr, keys: foundationAttributeKeys, droppingErrors: true)
    }

    public init<S: AttributeScope>(_ nsStr: NSAttributedString, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        try self.init(nsStr, including: S.self)
    }

    public init<S: AttributeScope>(_ nsStr: NSAttributedString, including scope: S.Type) throws {
        try self.init(nsStr, keys: scope.nashiAttributeKeyTypes())
    }

    private init(_ source: NSAttributedString, keys: AttributeKeyTable, droppingErrors: Bool = false) throws {
        let text = source.string
        var runs: [(length: Int, attributes: AttributeContainer)] = []
        var error: Error?
        source.enumerateAttributes(in: NSRange(location: 0, length: source.length)) { attributes, range, stop in
            do {
                let container = try AttributeContainer(attributes, keys: keys, droppingErrors: droppingErrors)
                runs.append((range.length, container))
            } catch let caught {
                error = caught
                stop.pointee = true
            }
        }
        if let error { throw error }
        self.init(nashiString: text, utf16Runs: runs)
    }
}

extension NSAttributedString {
    public convenience init(_ attrStr: AttributedString) {
        try! self.init(attrStr, keys: foundationAttributeKeys, droppingErrors: true)
    }

    public convenience init<S: AttributeScope>(_ attrStr: AttributedString, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        try self.init(attrStr, including: S.self)
    }

    public convenience init<S: AttributeScope>(_ attrStr: AttributedString, including scope: S.Type) throws {
        try self.init(attrStr, keys: scope.nashiAttributeKeyTypes())
    }

    private convenience init(_ source: AttributedString, keys: AttributeKeyTable, droppingErrors: Bool = false) throws {
        let text = String(source.characters)
        let result = NSMutableAttributedString(string: text)
        var location = 0
        for run in source.runs {
            let length = source.nashiUTF16Count(in: run.range)
            let attributes = try Dictionary(run.attributes, keys: keys, droppingErrors: droppingErrors)
            if !attributes.isEmpty {
                result.setAttributes(attributes, range: NSRange(location: location, length: length))
            }
            location += length
        }
        self.init(attributedString: result)
    }
}

extension AttributeContainer {
    public init(_ dictionary: [NSAttributedString.Key: Any]) {
        try! self.init(dictionary, keys: foundationAttributeKeys, droppingErrors: true)
    }

    public init<S: AttributeScope>(_ dictionary: [NSAttributedString.Key: Any], including scope: KeyPath<AttributeScopes, S.Type>) throws {
        try self.init(dictionary, including: S.self)
    }

    public init<S: AttributeScope>(_ dictionary: [NSAttributedString.Key: Any], including scope: S.Type) throws {
        try self.init(dictionary, keys: scope.nashiAttributeKeyTypes())
    }

    fileprivate init(_ dictionary: [NSAttributedString.Key: Any], keys: AttributeKeyTable, droppingErrors: Bool = false) throws {
        self.init()
        for (name, value) in dictionary {
            guard let key = keys[name.rawValue] else { continue }
            do {
                try key.read(value, into: &self)
            } catch {
                if !droppingErrors { throw error }
            }
        }
    }
}

extension Dictionary where Key == NSAttributedString.Key, Value == Any {
    public init(_ container: AttributeContainer) {
        try! self.init(container, keys: foundationAttributeKeys, droppingErrors: true)
    }

    public init<S: AttributeScope>(_ container: AttributeContainer, including scope: KeyPath<AttributeScopes, S.Type>) throws {
        try self.init(container, including: S.self)
    }

    public init<S: AttributeScope>(_ container: AttributeContainer, including scope: S.Type) throws {
        try self.init(container, keys: scope.nashiAttributeKeyTypes())
    }

    fileprivate init(_ container: AttributeContainer, keys: AttributeKeyTable, droppingErrors: Bool = false) throws {
        self.init()
        for (name, key) in keys {
            do {
                self[NSAttributedString.Key(name)] = try key.write(container)
            } catch {
                if !droppingErrors { throw error }
            }
        }
    }
}

extension Range where Bound == AttributedString.Index {
    public init?<S: AttributedStringProtocol>(_ range: NSRange, in string: S) {
        guard range.location != NSNotFound else { return nil }
        self.init(nashiUTF16Location: range.location, length: range.length, in: string)
    }
}
