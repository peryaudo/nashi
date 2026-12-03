// SPDX-License-Identifier: Apache-2.0
// The members of the string class, of the mutable string class and of String that take or return
// Swift types, and the encoding constants, declared from
// https://developer.apple.com/documentation/foundation/nsstring,
// https://developer.apple.com/documentation/foundation/nsstringencoding and the pages of the
// members (docs/spec/Foundation/NSString.md, "What Nashi declares"). The class, its primitive
// members and init(string:) come from <Foundation/NSString.h>, the mutable class from
// <Foundation/NSMutableString.h>, init(stringLiteral:) from Bridge/StringMembers.swift. None of
// the members here carries a selector yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public var NSASCIIStringEncoding: UInt { nashiUnimplemented("NSASCIIStringEncoding") }
public var NSUTF8StringEncoding: UInt { nashiUnimplemented("NSUTF8StringEncoding") }
public var NSISOLatin1StringEncoding: UInt { nashiUnimplemented("NSISOLatin1StringEncoding") }
public var NSMacOSRomanStringEncoding: UInt { nashiUnimplemented("NSMacOSRomanStringEncoding") }
public var NSUnicodeStringEncoding: UInt { nashiUnimplemented("NSUnicodeStringEncoding") }
public var NSUTF16StringEncoding: UInt { nashiUnimplemented("NSUTF16StringEncoding") }
public var NSUTF16BigEndianStringEncoding: UInt { nashiUnimplemented("NSUTF16BigEndianStringEncoding") }
public var NSUTF16LittleEndianStringEncoding: UInt { nashiUnimplemented("NSUTF16LittleEndianStringEncoding") }
public var NSUTF32StringEncoding: UInt { nashiUnimplemented("NSUTF32StringEncoding") }
public var NSUTF32BigEndianStringEncoding: UInt { nashiUnimplemented("NSUTF32BigEndianStringEncoding") }
public var NSUTF32LittleEndianStringEncoding: UInt { nashiUnimplemented("NSUTF32LittleEndianStringEncoding") }

extension NSString: NSSecureCoding {}

extension NSString {
    public typealias CompareOptions = String.CompareOptions

    @nonobjc
    public convenience init(string aString: NSString) {
        nashiUnimplemented("NSString.init(string:)")
    }

    @nonobjc
    public convenience init(characters: UnsafePointer<unichar>, length: Int) {
        nashiUnimplemented("NSString.init(characters:length:)")
    }

    @nonobjc
    public convenience init?(utf8String nullTerminatedCString: UnsafePointer<CChar>) {
        nashiUnimplemented("NSString.init(utf8String:)")
    }

    @nonobjc
    public convenience init?(bytes: UnsafeRawPointer, length len: Int, encoding: UInt) {
        nashiUnimplemented("NSString.init(bytes:length:encoding:)")
    }

    @nonobjc
    public convenience init?(data: Data, encoding: UInt) {
        nashiUnimplemented("NSString.init(data:encoding:)")
    }

    @nonobjc
    public convenience init?(cString nullTerminatedCString: UnsafePointer<CChar>, encoding: UInt) {
        nashiUnimplemented("NSString.init(cString:encoding:)")
    }

    @discardableResult
    public func lengthOfBytes(using enc: UInt) -> Int {
        nashiUnimplemented("NSString.lengthOfBytes(using:)")
    }

    @discardableResult
    public func maximumLengthOfBytes(using enc: UInt) -> Int {
        nashiUnimplemented("NSString.maximumLengthOfBytes(using:)")
    }

    @discardableResult
    public func compare(_ string: String) -> ComparisonResult {
        nashiUnimplemented("NSString.compare(_:)")
    }

    @discardableResult
    public func compare(_ string: String, options mask: NSString.CompareOptions = []) -> ComparisonResult {
        nashiUnimplemented("NSString.compare(_:options:)")
    }

    @discardableResult
    public func compare(_ string: String, options mask: NSString.CompareOptions = [], range rangeOfReceiverToCompare: NSRange) -> ComparisonResult {
        nashiUnimplemented("NSString.compare(_:options:range:)")
    }

    @discardableResult
    public func caseInsensitiveCompare(_ string: String) -> ComparisonResult {
        nashiUnimplemented("NSString.caseInsensitiveCompare(_:)")
    }

    @discardableResult
    public func hasPrefix(_ str: String) -> Bool {
        nashiUnimplemented("NSString.hasPrefix(_:)")
    }

    @discardableResult
    public func hasSuffix(_ str: String) -> Bool {
        nashiUnimplemented("NSString.hasSuffix(_:)")
    }

    @discardableResult
    public func isEqual(to aString: String) -> Bool {
        nashiUnimplemented("NSString.isEqual(to:)")
    }

    @discardableResult
    public func appending(_ aString: String) -> String {
        nashiUnimplemented("NSString.appending(_:)")
    }

    public var lowercased: String { nashiUnimplemented("NSString.lowercased") }

    public var uppercased: String { nashiUnimplemented("NSString.uppercased") }

    public var capitalized: String { nashiUnimplemented("NSString.capitalized") }

    @discardableResult
    public func components(separatedBy separator: String) -> [String] {
        nashiUnimplemented("NSString.components(separatedBy:)")
    }

    @discardableResult
    public func components(separatedBy separator: CharacterSet) -> [String] {
        nashiUnimplemented("NSString.components(separatedBy:)")
    }

    @discardableResult
    public func trimmingCharacters(in set: CharacterSet) -> String {
        nashiUnimplemented("NSString.trimmingCharacters(in:)")
    }

    @discardableResult
    public func substring(from: Int) -> String {
        nashiUnimplemented("NSString.substring(from:)")
    }

    @discardableResult
    public func substring(to: Int) -> String {
        nashiUnimplemented("NSString.substring(to:)")
    }

    @discardableResult
    public func substring(with range: NSRange) -> String {
        nashiUnimplemented("NSString.substring(with:)")
    }

    @discardableResult
    public func contains(_ str: String) -> Bool {
        nashiUnimplemented("NSString.contains(_:)")
    }

    @discardableResult
    public func range(of searchString: String) -> NSRange {
        nashiUnimplemented("NSString.range(of:)")
    }

    @discardableResult
    public func range(of searchString: String, options mask: NSString.CompareOptions = []) -> NSRange {
        nashiUnimplemented("NSString.range(of:options:)")
    }

    @discardableResult
    public func range(of searchString: String, options mask: NSString.CompareOptions = [], range rangeOfReceiverToSearch: NSRange) -> NSRange {
        nashiUnimplemented("NSString.range(of:options:range:)")
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet) -> NSRange {
        nashiUnimplemented("NSString.rangeOfCharacter(from:)")
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet, options mask: NSString.CompareOptions = []) -> NSRange {
        nashiUnimplemented("NSString.rangeOfCharacter(from:options:)")
    }

    @discardableResult
    public func rangeOfCharacter(from searchSet: CharacterSet, options mask: NSString.CompareOptions = [], range rangeOfReceiverToSearch: NSRange) -> NSRange {
        nashiUnimplemented("NSString.rangeOfCharacter(from:options:range:)")
    }

    @discardableResult
    public func replacingOccurrences(of target: String, with replacement: String) -> String {
        nashiUnimplemented("NSString.replacingOccurrences(of:with:)")
    }

    @discardableResult
    public func replacingOccurrences(of target: String, with replacement: String, options: NSString.CompareOptions = [], range searchRange: NSRange) -> String {
        nashiUnimplemented("NSString.replacingOccurrences(of:with:options:range:)")
    }

    @discardableResult
    public func replacingCharacters(in range: NSRange, with replacement: String) -> String {
        nashiUnimplemented("NSString.replacingCharacters(in:with:)")
    }

    @discardableResult
    public func rangeOfComposedCharacterSequence(at index: Int) -> NSRange {
        nashiUnimplemented("NSString.rangeOfComposedCharacterSequence(at:)")
    }

    @discardableResult
    public func rangeOfComposedCharacterSequences(for range: NSRange) -> NSRange {
        nashiUnimplemented("NSString.rangeOfComposedCharacterSequences(for:)")
    }

    public var doubleValue: Double { nashiUnimplemented("NSString.doubleValue") }

    public var floatValue: Float { nashiUnimplemented("NSString.floatValue") }

    public var intValue: Int32 { nashiUnimplemented("NSString.intValue") }

    public var integerValue: Int { nashiUnimplemented("NSString.integerValue") }

    public var longLongValue: Int64 { nashiUnimplemented("NSString.longLongValue") }

    public var boolValue: Bool { nashiUnimplemented("NSString.boolValue") }

    @discardableResult
    public func canBeConverted(to encoding: UInt) -> Bool {
        nashiUnimplemented("NSString.canBeConverted(to:)")
    }

    @discardableResult
    public func data(using encoding: UInt) -> Data? {
        nashiUnimplemented("NSString.data(using:)")
    }

    @discardableResult
    public func data(using encoding: UInt, allowLossyConversion lossy: Bool) -> Data? {
        nashiUnimplemented("NSString.data(using:allowLossyConversion:)")
    }

    public var fastestEncoding: UInt { nashiUnimplemented("NSString.fastestEncoding") }

    public var smallestEncoding: UInt { nashiUnimplemented("NSString.smallestEncoding") }

    public var utf8String: UnsafePointer<CChar>? { nashiUnimplemented("NSString.utf8String") }

    @discardableResult
    public func cString(using encoding: UInt) -> UnsafePointer<CChar>? {
        nashiUnimplemented("NSString.cString(using:)")
    }

    @discardableResult
    public class func path(withComponents components: [String]) -> String {
        nashiUnimplemented("NSString.path(withComponents:)")
    }

    public var pathComponents: [String] { nashiUnimplemented("NSString.pathComponents") }

    public var isAbsolutePath: Bool { nashiUnimplemented("NSString.isAbsolutePath") }

    public var lastPathComponent: String { nashiUnimplemented("NSString.lastPathComponent") }

    public var pathExtension: String { nashiUnimplemented("NSString.pathExtension") }

    @discardableResult
    public func appendingPathComponent(_ str: String) -> String {
        nashiUnimplemented("NSString.appendingPathComponent(_:)")
    }

    @discardableResult
    public func appendingPathExtension(_ str: String) -> String? {
        nashiUnimplemented("NSString.appendingPathExtension(_:)")
    }

    public var deletingLastPathComponent: String { nashiUnimplemented("NSString.deletingLastPathComponent") }

    public var deletingPathExtension: String { nashiUnimplemented("NSString.deletingPathExtension") }

}

extension NSMutableString {
    @discardableResult
    public func replaceOccurrences(of target: String, with replacement: String, options: NSString.CompareOptions = [], range searchRange: NSRange) -> Int {
        nashiUnimplemented("NSMutableString.replaceOccurrences(of:with:options:range:)")
    }
}

extension String {
    public init(_ cocoaString: NSString) {
        nashiUnimplemented("String.init(_:)")
    }
}
