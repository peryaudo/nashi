// SPDX-License-Identifier: Apache-2.0
// Declarations and behavior from docs/spec/Foundation/NSAttributedString.md [AS], [ASc],
// [ASm], [K], [EO] and the oracle answers there. Coding is outside this area.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSAttributedString)
open class NSAttributedString: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    public typealias Key = __NSAttributedStringKey

    @frozen
    public struct EnumerationOptions: OptionSet, BitwiseCopyable, Sendable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }

        public static let reverse = Self(rawValue: 1 << 1)
        public static let longestEffectiveRangeNotRequired = Self(rawValue: 1 << 20)
    }

    internal var units: [UInt16]
    internal var runs: AttributeRuns

    internal init(units: [UInt16], runs: AttributeRuns) {
        self.units = units
        self.runs = runs
        super.init()
    }

    public convenience init(string str: String) {
        self.init(string: str, attributes: nil)
    }

    public init(string str: String, attributes attrs: [Key: Any]? = nil) {
        units = Array(str.utf16)
        runs = AttributeRuns(length: units.count, values: Attributes(keys: attrs ?? [:]))
        super.init()
    }

    public convenience init(attributedString attrStr: NSAttributedString) {
        self.init(units: attrStr.units, runs: attrStr.runs)
    }

    // docs/spec/Foundation/NSCoding.md D2.
    open class var supportsSecureCoding: Bool { true }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSAttributedString.init(coder:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSAttributedString.encode(with:)")
    }

    open var string: String { String(decoding: units, as: UTF16.self) }
    open var length: Int { units.count }

    internal func checked(_ range: NSRange) -> Range<Int> {
        precondition(range.location >= 0 && range.location <= length &&
                     range.length >= 0 && range.length <= length - range.location)
        return range.location..<NSMaxRange(range)
    }

    open func attributedSubstring(from range: NSRange) -> NSAttributedString {
        let span = checked(range)
        let characters = Array(units[span])
        let part = runs.slice(span)
        if self is NSMutableAttributedString {
            return NSMutableAttributedString(units: characters, runs: part)
        }
        return NSAttributedString(units: characters, runs: part)
    }

    private func lookup(_ location: Int, _ name: NSString?, _ range: UnsafeMutablePointer<NSRange>?,
                        limit: NSRange? = nil) -> Attributes {
        if let limit { _ = checked(limit) }
        precondition(location >= 0 && (location < length || (limit == nil && length == 0 && location == 0)))
        let (values, effective) = runs.lookup(at: location, expanding: name, within: range == nil ? nil : limit)
        range?.pointee = effective
        return values
    }

    open func attributes(at location: Int, effectiveRange range: UnsafeMutablePointer<NSRange>?) -> [Key: Any] {
        lookup(location, nil, range).keyed
    }

    open func attributes(at location: Int, longestEffectiveRange range: UnsafeMutablePointer<NSRange>?,
                         in rangeLimit: NSRange) -> [Key: Any] {
        lookup(location, nil, range, limit: rangeLimit).keyed
    }

    open func attribute(_ attrName: Key, at location: Int, effectiveRange range: UnsafeMutablePointer<NSRange>?) -> Any? {
        let name = attrName.rawValue as NSString
        return lookup(location, name, range)[name]
    }

    open func attribute(_ attrName: Key, at location: Int, longestEffectiveRange range: UnsafeMutablePointer<NSRange>?,
                        in rangeLimit: NSRange) -> Any? {
        let name = attrName.rawValue as NSString
        return lookup(location, name, range, limit: rangeLimit)[name]
    }

    open func enumerateAttributes(in range: NSRange, options opts: EnumerationOptions = [],
                                  using block: ([Key: Any], NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        walk(range, opts, name: nil) { block($0.keyed, $1, $2) }
    }

    open func enumerateAttribute(_ attrName: Key, in range: NSRange, options opts: EnumerationOptions = [],
                                 using block: (Any?, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let name = attrName.rawValue as NSString
        walk(range, opts, name: name) { block($0[name], $1, $2) }
    }

    private func walk(_ range: NSRange, _ options: EnumerationOptions, name: NSString?,
                      block: (Attributes, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        guard range.length != 0 else { return }
        var remaining = checked(range)
        let backwards = options.contains(.reverse)
        let expanding = options.contains(.longestEffectiveRangeNotRequired) ? nil : name
        var stop = ObjCBool(false)
        while !remaining.isEmpty {
            let index = backwards ? remaining.upperBound - 1 : remaining.lowerBound
            let limit = NSMakeRange(remaining.lowerBound, remaining.count)
            let (values, part) = runs.lookup(at: index, expanding: expanding, within: limit)
            let before = length
            block(values, part, &stop)
            if stop.boolValue { break }
            // E4. Only the handed range can change, leaving the prefix at its old indexes.
            if backwards {
                remaining = remaining.lowerBound..<part.location
            } else {
                let delta = length - before
                remaining = (NSMaxRange(part) + delta)..<(remaining.upperBound + delta)
            }
        }
    }

    open func isEqual(to other: NSAttributedString) -> Bool {
        self === other || (units == other.units && runs.matches(other.runs))
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSAttributedString else { return false }
        return isEqual(to: other)
    }

    open override var hash: Int { units.hashValue }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any { self }

    @objc(mutableCopyWithZone:)
    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableAttributedString(attributedString: self)
    }
}

// U26. NSObject sends the message implemented in AttributedStringSupport.m.
@_cdecl("_NashiAttributedStringDescription")
internal func attributedStringDescription(_ text: NSAttributedString) -> NSString {
    var result = ""
    text.enumerateAttributes(in: NSMakeRange(0, text.length)) { values, range, _ in
        result += String(decoding: text.units[text.checked(range)], as: UTF16.self) + "{\n"
        for (key, value) in values.sorted(by: { $0.key.rawValue < $1.key.rawValue }) {
            result += "    \(key.rawValue) = \(value);\n"
        }
        result += "}"
    }
    return result as NSString
}
