// SPDX-License-Identifier: Apache-2.0
// The members of the string class, of the mutable string class and of String that take or return
// Swift types, and the encoding constants, declared from
// https://developer.apple.com/documentation/foundation/nsstring,
// https://developer.apple.com/documentation/foundation/nsstringencoding and the pages of the
// members (docs/spec/Foundation/NSString.md, "What Nashi declares"). The class, its primitive
// members and init(string:) come from <Foundation/NSString.h>, the mutable class from
// <Foundation/NSMutableString.h>, and init(stringLiteral:) from Bridge/StringMembers.swift.
// The one-argument comparisons expose their selectors for Objective-C dispatch.

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

public var NSASCIIStringEncoding: UInt { String.Encoding.ascii.rawValue }
public var NSUTF8StringEncoding: UInt { String.Encoding.utf8.rawValue }
public var NSISOLatin1StringEncoding: UInt { String.Encoding.isoLatin1.rawValue }
public var NSMacOSRomanStringEncoding: UInt { String.Encoding.macOSRoman.rawValue }
public var NSUnicodeStringEncoding: UInt { String.Encoding.unicode.rawValue }
public var NSUTF16StringEncoding: UInt { String.Encoding.utf16.rawValue }
public var NSUTF16BigEndianStringEncoding: UInt { String.Encoding.utf16BigEndian.rawValue }
public var NSUTF16LittleEndianStringEncoding: UInt { String.Encoding.utf16LittleEndian.rawValue }
public var NSUTF32StringEncoding: UInt { String.Encoding.utf32.rawValue }
public var NSUTF32BigEndianStringEncoding: UInt { String.Encoding.utf32BigEndian.rawValue }
public var NSUTF32LittleEndianStringEncoding: UInt { String.Encoding.utf32LittleEndian.rawValue }

extension NSString: NSSecureCoding {}

extension NSString {
    public typealias CompareOptions = String.CompareOptions

    @nonobjc
    public convenience init(string aString: NSString) {
        let units = aString.units
        self.init(characters: units, length: units.count)
    }

    @nonobjc
    public convenience init?(utf8String nullTerminatedCString: UnsafePointer<CChar>) {
        var count = 0
        while nullTerminatedCString[count] != 0 {
            count += 1
        }
        guard let units = decodeText(UnsafeRawBufferPointer(start: nullTerminatedCString, count: count), .utf8) else {
            return nil
        }
        self.init(characters: units, length: units.count)
    }

    @nonobjc
    public convenience init?(bytes: UnsafeRawPointer, length len: Int, encoding: UInt) {
        let encoding = StringEncoding(encoding, for: "NSString.init(bytes:length:encoding:)")
        guard len >= 0 else {
            fatalError("NSString.init(bytes:length:encoding:): the length must not be negative")
        }
        guard let units = decodeText(UnsafeRawBufferPointer(start: bytes, count: len), encoding) else {
            return nil
        }
        self.init(characters: units, length: units.count)
    }

    @nonobjc
    public convenience init?(data: Data, encoding: UInt) {
        let encoding = StringEncoding(encoding, for: "NSString.init(data:encoding:)")
        guard let units = data.withUnsafeBytes({ decodeText($0, encoding) }) else {
            return nil
        }
        self.init(characters: units, length: units.count)
    }

    @nonobjc
    public convenience init?(cString nullTerminatedCString: UnsafePointer<CChar>, encoding: UInt) {
        let encoding = StringEncoding(encoding, for: "NSString.init(cString:encoding:)")
        var count = 0
        while nullTerminatedCString[count] != 0 {
            count += 1
        }
        guard let units = decodeText(UnsafeRawBufferPointer(start: nullTerminatedCString, count: count), encoding) else {
            return nil
        }
        self.init(characters: units, length: units.count)
    }

    @discardableResult
    public func lengthOfBytes(using enc: UInt) -> Int {
        encodeText(units, StringEncoding(enc, for: "NSString.lengthOfBytes(using:)"), lossy: false, external: false)?.count ?? 0
    }

    @discardableResult
    public func maximumLengthOfBytes(using enc: UInt) -> Int {
        switch StringEncoding(enc, for: "NSString.maximumLengthOfBytes(using:)") {
        case .ascii, .latin1, .macRoman: return length
        case .utf8: return length * 3
        case .utf16: return length * 2
        case .utf32: return length * 4
        }
    }

    // docs/spec/Foundation/NSSet.md X1: NSArray sorting sends compare: to the member.
    @objc(compare:)
    @discardableResult
    public func compare(_ string: String) -> ComparisonResult {
        compare(string, options: [], range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func compare(_ string: String, options mask: NSString.CompareOptions = []) -> ComparisonResult {
        compare(string, options: mask, range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func compare(_ string: String, options mask: NSString.CompareOptions = [], range rangeOfReceiverToCompare: NSRange) -> ComparisonResult {
        let units = units
        let range = checkedRange(rangeOfReceiverToCompare, in: units.count, "NSString.compare(_:options:range:)")
        let order = compareText(StringUnits(units, start: range.lowerBound, count: range.count), StringUnits(unitsOf(string)), ComparisonFlags(mask))
        return order < 0 ? .orderedAscending : order > 0 ? .orderedDescending : .orderedSame
    }

    @discardableResult
    public func compare(_ string: String, options mask: NSString.CompareOptions = [], range rangeOfReceiverToCompare: NSRange, locale: Any?) -> ComparisonResult {
        guard let locale = locale as? Locale else {
            return compare(string, options: mask, range: rangeOfReceiverToCompare)
        }
        let units = units
        let range = checkedRange(rangeOfReceiverToCompare, in: units.count, "NSString.compare(_:options:range:locale:)")
        let receiver = String(decoding: units[range], as: UTF16.self)
        return String.Comparator(options: mask, locale: locale).compare(receiver, string)
    }

    @objc(caseInsensitiveCompare:)
    @discardableResult
    public func caseInsensitiveCompare(_ string: String) -> ComparisonResult {
        compare(string, options: .caseInsensitive, range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func hasPrefix(_ str: String) -> Bool {
        let units = units, wanted = unitsOf(str)
        return !wanted.isEmpty && wanted.count <= units.count && units[..<wanted.count].elementsEqual(wanted)
    }

    @discardableResult
    public func hasSuffix(_ str: String) -> Bool {
        let units = units, wanted = unitsOf(str)
        return !wanted.isEmpty && wanted.count <= units.count && units[(units.count - wanted.count)...].elementsEqual(wanted)
    }

    @discardableResult
    public func isEqual(to aString: String) -> Bool {
        units == unitsOf(aString)
    }

    @discardableResult
    public func appending(_ aString: String) -> String {
        string(of: units + unitsOf(aString))
    }

    public var lowercased: String { string(of: lowercasedUnits(units)) }

    public var uppercased: String { string(of: uppercasedUnits(units)) }

    public var capitalized: String { string(of: capitalizedUnits(units)) }

    @discardableResult
    public func components(separatedBy separator: String) -> [String] {
        let units = units
        var pieces: [String] = []
        var start = 0
        for found in occurrences(of: unitsOf(separator), in: units, [], 0..<units.count) {
            pieces.append(string(of: units[start..<found.lowerBound]))
            start = found.upperBound
        }
        pieces.append(string(of: units[start...]))
        return pieces
    }

    @discardableResult
    public func components(separatedBy separator: CharacterSet) -> [String] {
        let units = units
        var pieces: [String] = []
        var start = 0
        var index = 0
        while index < units.count {
            let current = scalar(in: units, at: index)
            if separator.holds(current.value) {
                pieces.append(string(of: units[start..<index]))
                start = index + current.count
            }
            index += current.count
        }
        pieces.append(string(of: units[start...]))
        return pieces
    }

    @discardableResult
    public func trimmingCharacters(in set: CharacterSet) -> String {
        let units = units
        var start = 0
        var end = units.count
        while start < end {
            let current = scalar(in: units, at: start)
            guard set.holds(current.value) else {
                break
            }
            start += current.count
        }
        while end > start {
            let last = scalar(in: Array(units[start..<end]), before: end - start)
            guard set.holds(last.value) else {
                break
            }
            end -= last.count
        }
        return string(of: units[start..<end])
    }

    @discardableResult
    public func substring(from: Int) -> String {
        let units = units
        guard from >= 0 && from <= units.count else {
            nashiUnimplemented("NSString.substring(from:)")
        }
        return string(of: units[from...])
    }

    @discardableResult
    public func substring(to: Int) -> String {
        let units = units
        guard to >= 0 && to <= units.count else {
            nashiUnimplemented("NSString.substring(to:)")
        }
        return string(of: units[..<to])
    }

    @discardableResult
    public func substring(with range: NSRange) -> String {
        let units = units
        return string(of: units[checkedRange(range, in: units.count, "NSString.substring(with:)")])
    }

    @discardableResult
    public func contains(_ str: String) -> Bool {
        range(of: str).location != NSNotFound
    }

    @discardableResult
    public func range(of searchString: String) -> NSRange {
        range(of: searchString, options: [], range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func range(of searchString: String, options mask: NSString.CompareOptions = []) -> NSRange {
        range(of: searchString, options: mask, range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func range(of searchString: String, options mask: NSString.CompareOptions = [], range rangeOfReceiverToSearch: NSRange) -> NSRange {
        let units = units
        let range = checkedRange(rangeOfReceiverToSearch, in: units.count, "NSString.range(of:options:range:)")
        guard let found = findText(units, unitsOf(searchString), in: range, ComparisonFlags(mask)) else {
            return NSRange(location: NSNotFound, length: 0)
        }
        return NSRange(location: found.lowerBound, length: found.count)
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet) -> NSRange {
        rangeOfCharacter(from: searchSet, options: [], range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet, options mask: NSString.CompareOptions = []) -> NSRange {
        rangeOfCharacter(from: searchSet, options: mask, range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet, options mask: NSString.CompareOptions = [], range rangeOfReceiverToSearch: NSRange) -> NSRange {
        rangeOfCharacter(from: searchSet, options: mask, range: rangeOfReceiverToSearch, splitStarter: nil)
    }

    func rangeOfCharacter(from searchSet: CharacterSet, options mask: NSString.CompareOptions,
                          range rangeOfReceiverToSearch: NSRange, splitStarter: Int?) -> NSRange {
        let all = units
        let range = checkedRange(rangeOfReceiverToSearch, in: all.count, "NSString.rangeOfCharacter(from:options:range:)")
        let units = Array(all[range])
        let backwards = mask.contains(.backwards), anchored = mask.contains(.anchored)
        var index = backwards ? units.count : 0
        while backwards ? index > 0 : index < units.count {
            let current = backwards ? scalar(in: units, before: index) : scalar(in: units, at: index)
            let start = backwards ? index - current.count : index
            let location = range.lowerBound + start
            let member = location == splitStarter && current.count == 2 ? UInt32(units[start + 1]) : current.value
            if searchSet.holds(member) {
                return NSRange(location: location, length: current.count)
            }
            if anchored {
                break
            }
            index = backwards ? start : start + current.count
        }
        return NSRange(location: NSNotFound, length: 0)
    }

    @discardableResult
    public func replacingOccurrences(of target: String, with replacement: String) -> String {
        replacingOccurrences(of: target, with: replacement, options: [], range: NSRange(location: 0, length: length))
    }

    @discardableResult
    public func replacingOccurrences(of target: String, with replacement: String, options: NSString.CompareOptions = [], range searchRange: NSRange) -> String {
        let units = units
        let range = checkedRange(searchRange, in: units.count, "NSString.replacingOccurrences(of:with:options:range:)")
        let found = occurrences(of: unitsOf(target), in: units, options, range).sorted { $0.lowerBound < $1.lowerBound }
        let inserted = unitsOf(replacement)
        var result: [UInt16] = []
        var start = 0
        for match in found {
            result.append(contentsOf: units[start..<match.lowerBound])
            result.append(contentsOf: inserted)
            start = match.upperBound
        }
        result.append(contentsOf: units[start...])
        return string(of: result)
    }

    @discardableResult
    public func replacingCharacters(in range: NSRange, with replacement: String) -> String {
        let units = units
        let range = checkedRange(range, in: units.count, "NSString.replacingCharacters(in:with:)")
        return string(of: units[..<range.lowerBound] + unitsOf(replacement) + units[range.upperBound...])
    }

    @discardableResult
    public func rangeOfComposedCharacterSequence(at index: Int) -> NSRange {
        let units = units
        guard index >= 0 && index < units.count else {
            fatalError("NSString.rangeOfComposedCharacterSequence(at:): the index must be less than the length")
        }
        let range = composedRange(of: StringUnits(units), at: index, grapheme: false)
        return NSRange(location: range.lowerBound, length: range.count)
    }

    @discardableResult
    public func rangeOfComposedCharacterSequences(for range: NSRange) -> NSRange {
        let units = units
        let range = checkedRange(range, in: units.count, "NSString.rangeOfComposedCharacterSequences(for:)")
        guard range.lowerBound < units.count else {
            return NSRange(location: range.lowerBound, length: 0)
        }
        let text = StringUnits(units)
        let first = composedRange(of: text, at: range.lowerBound, grapheme: false)
        let last = range.count > 1 ? composedRange(of: text, at: range.upperBound - 1, grapheme: false) : first
        return NSRange(location: first.lowerBound, length: last.upperBound - first.lowerBound)
    }

    public var doubleValue: Double { Foundation.doubleValue(of: units) }

    public var floatValue: Float { Float(Foundation.doubleValue(of: units)) }

    public var intValue: Int32 { Int32(clamping: Foundation.integerValue(of: units)) }

    public var integerValue: Int { Int(Foundation.integerValue(of: units)) }

    public var longLongValue: Int64 { Foundation.integerValue(of: units) }

    public var boolValue: Bool { Foundation.boolValue(of: units) }

    @discardableResult
    public func canBeConverted(to encoding: UInt) -> Bool {
        let encoding = StringEncoding(encoding, for: "NSString.canBeConverted(to:)")
        if case .utf8 = encoding {
            return true
        }
        return encodeText(units, encoding, lossy: false, external: false) != nil
    }

    @discardableResult
    public func data(using encoding: UInt) -> Data? {
        data(using: encoding, allowLossyConversion: false)
    }

    @discardableResult
    public func data(using encoding: UInt, allowLossyConversion lossy: Bool) -> Data? {
        encodeText(units, StringEncoding(encoding, for: "NSString.data(using:allowLossyConversion:)"), lossy: lossy, external: true).map { Data($0) }
    }

    public var fastestEncoding: UInt { stringEverWide(self) != 0 || units.contains { $0 > 0x7F } ? 10 : 1 }

    public var smallestEncoding: UInt { smallestEncodingValue(of: units) }

    public var utf8String: UnsafePointer<CChar>? { encodeText(units, .utf8, lossy: false, external: false).map(heldBytes) }

    @discardableResult
    public func cString(using encoding: UInt) -> UnsafePointer<CChar>? {
        encodeText(units, StringEncoding(encoding, for: "NSString.cString(using:)"), lossy: false, external: false).map(heldBytes)
    }

    @discardableResult
    public class func path(withComponents components: [String]) -> String {
        Foundation.path(withComponents: components)
    }

    public var pathComponents: [String] { Foundation.pathComponents(of: string(of: units)) }

    public var isAbsolutePath: Bool { Foundation.isAbsolutePath(string(of: units)) }

    public var lastPathComponent: String { Foundation.lastPathComponent(of: string(of: units)) }

    public var pathExtension: String { Foundation.pathExtension(of: string(of: units)) }

    @discardableResult
    public func appendingPathComponent(_ str: String) -> String {
        Foundation.appendingPathComponent(str, to: string(of: units))
    }

    @discardableResult
    public func appendingPathExtension(_ str: String) -> String? {
        Foundation.appendingPathExtension(str, to: string(of: units))
    }

    public var deletingLastPathComponent: String { Foundation.deletingLastPathComponent(of: string(of: units)) }

    public var deletingPathExtension: String { Foundation.deletingPathExtension(of: string(of: units)) }

}

extension NSMutableString {
    @discardableResult
    public func replaceOccurrences(of target: String, with replacement: String, options: NSString.CompareOptions = [], range searchRange: NSRange) -> Int {
        let units = units
        let range = checkedRange(searchRange, in: units.count, "NSMutableString.replaceOccurrences(of:with:options:range:)")
        let found = occurrences(of: unitsOf(target), in: units, options, range).sorted { $0.lowerBound > $1.lowerBound }
        for match in found {
            replaceCharacters(in: NSRange(location: match.lowerBound, length: match.count), with: replacement)
        }
        return found.count
    }
}

@_silgen_name("_NashiStringEverWide")
private func stringEverWide(_ string: NSString) -> CInt

@_silgen_name("_NashiStringAutoreleasedBytes")
private func autoreleasedBytes(_ bytes: UnsafeRawPointer, _ length: UInt) -> UnsafePointer<CChar>

/// A copy of the bytes with a terminator after them, which lives as long as an autoreleased
/// object does.
private func heldBytes(_ bytes: [UInt8]) -> UnsafePointer<CChar> {
    (bytes + [0]).withUnsafeBytes { autoreleasedBytes($0.baseAddress!, UInt(bytes.count)) }
}

/// The code units of the object a String bridges to, which are those of the object it was made
/// from where it was made from one.
private func unitsOf(_ string: String) -> [UInt16] {
    string._bridgeToObjectiveC().units
}

func string(of units: some Sequence<UInt16>) -> String {
    String(decoding: Array(units), as: UTF16.self)
}

/// The range as indexes of text of `count` code units. A range that reaches outside the text
/// raises an exception by the page of each member, which is not implemented.
private func checkedRange(_ range: NSRange, in count: Int, _ api: String) -> Range<Int> {
    guard range.location >= 0 && range.length >= 0 && range.location <= count && range.length <= count - range.location else {
        nashiUnimplemented(api)
    }
    return range.location..<(range.location + range.length)
}

/// Every match of `target` in `range`, each search beginning where the match before it ended
/// (with `backwards`, ending where it began).
private func occurrences(of target: [UInt16], in units: [UInt16], _ options: String.CompareOptions, _ range: Range<Int>) -> [Range<Int>] {
    let flags = ComparisonFlags(options)
    var found: [Range<Int>] = []
    var remaining = range
    while let match = findText(units, target, in: remaining, flags), !match.isEmpty {
        found.append(match)
        remaining = flags.backwards ? remaining.lowerBound..<match.lowerBound : match.upperBound..<remaining.upperBound
    }
    return found
}

private func smallestEncodingValue(of units: [UInt16]) -> UInt {
    if !units.contains(where: { $0 > 0x7F }) {
        return 1
    }
    return encodeText(units, .macRoman, lossy: false, external: false) != nil ? 30 : 10
}

extension NSString {
    /// The code units of the string, read through its primitive members.
    var units: [UInt16] {
        let count = length
        guard count > 0 else {
            return []
        }
        return [UInt16](unsafeUninitializedCapacity: count) { buffer, used in
            getCharacters(buffer.baseAddress!, range: NSRange(location: 0, length: count))
            used = count
        }
    }
}
