// SPDX-License-Identifier: Apache-2.0
// Declarations and behavior from docs/spec/Foundation/NSAttributedString.md [AS], [ASc],
// [ASm], [K], [EO] and the oracle answers there.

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

    // NSObject.init() for subclasses that supply their own string and attributes (N6).
    public override init() {
        units = []
        runs = AttributeRuns(length: 0, values: [:])
        super.init()
    }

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
        let characters = Array(attrStr.string.utf16)
        self.init(units: characters, runs: AttributeRuns(copying: attrStr, in: characters.indices))
    }

    // docs/spec/Foundation/NSCoding.md D2.
    open class var supportsSecureCoding: Bool { true }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding else {
            nashiUnimplemented("NSAttributedString.init(coder:)")
        }
        guard let text = coder.decodeObject(of: NSString.self, forKey: "NSString"),
              let decoded = AttributeRuns(archive: coder, length: text.length) else {
            if coder.error == nil { coder.failWithError(codingError()) }
            return nil
        }
        units = text.units
        runs = decoded
        super.init()
    }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else {
            nashiUnimplemented("NSAttributedString.encode(with:)")
        }
        let characters = textUnits
        let text = self is NSMutableAttributedString
            ? makeMutableString(characters)
            : NSString(characters: characters, length: characters.count)
        let attributes = text.length == 0 ? nil : archiveAttributes(length: text.length)
        coder.encode(text, forKey: "NSString")
        if let attributes {
            coder.encode(attributes.values, forKey: "NSAttributes")
            if let info = attributes.info {
                coder.encode(info, forKey: "NSAttributeInfo")
            }
        }
    }

    private func archiveAttributes(length: Int) -> (values: NSObject, info: NSData?) {
        let first = effectiveRun(at: 0)
        var names: [NSString: NSString] = [:]
        if first.range.length == length {
            return (first.values.archiveDictionary(names: &names), nil)
        }

        var dictionaries: [Attributes] = []
        var info: [UInt8] = []
        forEachEffectiveRun(in: 0..<length) { values, range in
            let slot = dictionaries.firstIndex { $0.matches(values) } ?? dictionaries.count
            if slot == dictionaries.count { dictionaries.append(values) }
            appendArchiveInteger(range.length, to: &info)
            appendArchiveInteger(slot, to: &info)
        }
        let objects = dictionaries.map { $0.archiveDictionary(names: &names) }
        let data = info.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
        return (NSMutableArray(array: objects), data)
    }

    open var string: String { String(decoding: units, as: UTF16.self) }
    open var length: Int { string.utf16.count }

    // Honor a subclass's string override while retaining any unpaired UTF-16 units.
    private var textUnits: [UInt16] {
        let visible = string.utf16
        return visible.elementsEqual(String(decoding: units, as: UTF16.self).utf16) ? units : Array(visible)
    }

    internal func checked(_ range: NSRange) -> Range<Int> {
        let count = length
        precondition(range.location >= 0 && range.location <= count &&
                     range.length >= 0 && range.length <= count - range.location)
        return range.location..<NSMaxRange(range)
    }

    open func attributedSubstring(from range: NSRange) -> NSAttributedString {
        let span = checked(range)
        let characters = Array(textUnits.dropFirst(span.lowerBound).prefix(span.count))
        let part = AttributeRuns(copying: self, in: span)
        // U6, N1. Both receiver classes produce a mutable substring.
        return NSMutableAttributedString(units: characters, runs: part)
    }

    open func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [Key: Any] {
        precondition(location >= 0 && (location < units.count || (units.isEmpty && location == 0)))
        let (values, effective) = runs.lookup(at: location)
        range?.pointee = effective
        return values.keyed
    }

    private func effectiveRun(at location: Int) -> (values: Attributes, range: NSRange) {
        var range = NSMakeRange(0, 0)
        let values = attributes(at: location, effectiveRange: &range)
        return (Attributes(keys: values), range)
    }

    // Copies and attribute-only edits never shift the remaining text.
    internal func forEachEffectiveRun(in span: Range<Int>, _ visit: (Attributes, NSRange) -> Void) {
        var start = span.lowerBound
        while start < span.upperBound {
            let run = effectiveRun(at: start)
            let end = min(NSMaxRange(run.range), span.upperBound)
            visit(run.values, NSMakeRange(start, end - start))
            start = end
        }
    }

    // A2, L4. Even adjacent equal dictionaries may have separate effective ranges.
    private func run(at location: Int, for name: NSString?, within limit: NSRange,
                     longest: Bool) -> (Attributes, NSRange) {
        let current = effectiveRun(at: location)
        var start = current.range.location
        var end = NSMaxRange(current.range)
        if longest {
            while start > limit.location {
                let previous = effectiveRun(at: start - 1)
                guard previous.values.matches(current.values, for: name) else { break }
                start = previous.range.location
            }
            while end < NSMaxRange(limit) {
                let next = effectiveRun(at: end)
                guard next.values.matches(current.values, for: name) else { break }
                end = NSMaxRange(next.range)
            }
        }
        return (current.values, NSIntersectionRange(NSMakeRange(start, end - start), limit))
    }

    private func lookup(_ location: Int, _ name: NSString?, _ range: NSRangePointer?,
                        limit: NSRange) -> Attributes {
        _ = checked(limit)
        precondition(location >= 0 && location < length)
        guard let range else { return Attributes(keys: attributes(at: location, effectiveRange: nil)) }
        let (values, effective) = run(at: location, for: name, within: limit, longest: true)
        range.pointee = effective
        return values
    }

    open func attributes(at location: Int, longestEffectiveRange range: NSRangePointer?,
                         in rangeLimit: NSRange) -> [Key: Any] {
        lookup(location, nil, range, limit: rangeLimit).keyed
    }

    open func attribute(_ attrName: Key, at location: Int, effectiveRange range: NSRangePointer?) -> Any? {
        let name = attrName.rawValue as NSString
        return Attributes(keys: attributes(at: location, effectiveRange: range))[name]
    }

    open func attribute(_ attrName: Key, at location: Int, longestEffectiveRange range: NSRangePointer?,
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
        let longest = !options.contains(.longestEffectiveRangeNotRequired)
        var stop = ObjCBool(false)
        while !remaining.isEmpty {
            let index = backwards ? remaining.upperBound - 1 : remaining.lowerBound
            let limit = NSMakeRange(remaining.lowerBound, remaining.count)
            let (values, part) = run(at: index, for: name, within: limit, longest: longest)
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
        if self === other { return true }
        let characters = string.utf16
        guard characters.elementsEqual(other.string.utf16) else { return false }
        let count = characters.count
        var index = 0
        while index < count {
            let lhs = effectiveRun(at: index)
            let rhs = other.effectiveRun(at: index)
            guard lhs.values.matches(rhs.values) else { return false }
            index = min(NSMaxRange(lhs.range), NSMaxRange(rhs.range))
        }
        return true
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSAttributedString else { return false }
        return isEqual(to: other)
    }

    open override var hash: Int { Array(string.utf16).hashValue }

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
    let characters = Array(text.string.utf16)
    text.enumerateAttributes(in: NSMakeRange(0, characters.count)) { values, range, _ in
        result += String(decoding: characters[range.location..<NSMaxRange(range)], as: UTF16.self)
        result += (values as NSDictionary).description
    }
    return result as NSString
}
