// SPDX-License-Identifier: Apache-2.0
// The members that Foundation adds to String and StringProtocol and that swift-foundation does
// not declare for a build that is not Apple's framework, with the option and transform types they
// take and the character sets their probes pass, declared from
// https://developer.apple.com/documentation/swift/stringprotocol,
// https://developer.apple.com/documentation/swift/string,
// https://developer.apple.com/documentation/foundation/nsstring/enumerationoptions,
// https://developer.apple.com/documentation/foundation/stringtransform,
// https://developer.apple.com/documentation/foundation/characterset and the pages of the members
// (docs/spec/Foundation/String.md, "Declarations"). capitalized, data(using:allowLossyConversion:),
// components(separatedBy:) with a string, lineRange(for:), paragraphRange(for:),
// init(data:encoding:), init(bytes:encoding:) and String.Encoding are swift-foundation's;
// range(of:options:range:locale:) and replacingOccurrences(of:with:options:range:) are in
// Bridge/StringMembers.swift, init(format:_:) and init(format:arguments:) in
// Bridge/StringFormat.swift.

import FoundationEssentials
internal import NashiRuntime

extension NSString {
    public struct EnumerationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            nashiUnimplemented("NSString.EnumerationOptions.init(rawValue:)")
        }

        public static var byLines: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.byLines")
        }

        public static var byParagraphs: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.byParagraphs")
        }

        public static var byComposedCharacterSequences: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.byComposedCharacterSequences")
        }

        public static var byWords: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.byWords")
        }

        public static var bySentences: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.bySentences")
        }

        public static var reverse: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.reverse")
        }

        public static var substringNotRequired: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.substringNotRequired")
        }

        public static var localized: NSString.EnumerationOptions {
            nashiUnimplemented("NSString.EnumerationOptions.localized")
        }
    }
}

extension String {
    public typealias EnumerationOptions = NSString.EnumerationOptions
}

public struct StringTransform: Hashable, RawRepresentable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        nashiUnimplemented("StringTransform.init(_:)")
    }

    public init(rawValue: String) {
        nashiUnimplemented("StringTransform.init(rawValue:)")
    }

    public static var stripDiacritics: StringTransform {
        nashiUnimplemented("StringTransform.stripDiacritics")
    }

    public static var stripCombiningMarks: StringTransform {
        nashiUnimplemented("StringTransform.stripCombiningMarks")
    }

    public static var toLatin: StringTransform {
        nashiUnimplemented("StringTransform.toLatin")
    }

    public static var toXMLHex: StringTransform {
        nashiUnimplemented("StringTransform.toXMLHex")
    }

    public static var toUnicodeName: StringTransform {
        nashiUnimplemented("StringTransform.toUnicodeName")
    }

    public static var latinToKatakana: StringTransform {
        nashiUnimplemented("StringTransform.latinToKatakana")
    }

    public static var hiraganaToKatakana: StringTransform {
        nashiUnimplemented("StringTransform.hiraganaToKatakana")
    }

    public static var fullwidthToHalfwidth: StringTransform {
        nashiUnimplemented("StringTransform.fullwidthToHalfwidth")
    }
}

extension CharacterSet {
    public static var urlQueryAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlQueryAllowed")
    }

    public static var urlPathAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlPathAllowed")
    }

    public static var urlUserAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlUserAllowed")
    }

    public static var urlPasswordAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlPasswordAllowed")
    }

    public static var urlHostAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlHostAllowed")
    }

    public static var urlFragmentAllowed: CharacterSet {
        nashiUnimplemented("CharacterSet.urlFragmentAllowed")
    }

    public static var alphanumerics: CharacterSet {
        nashiUnimplemented("CharacterSet.alphanumerics")
    }

    public static var newlines: CharacterSet {
        nashiUnimplemented("CharacterSet.newlines")
    }

    public var inverted: CharacterSet {
        nashiUnimplemented("CharacterSet.inverted")
    }
}

extension StringProtocol {
    public func components(separatedBy separator: CharacterSet) -> [String] {
        nashiUnimplemented("StringProtocol.components(separatedBy:)")
    }

    public func trimmingCharacters(in set: CharacterSet) -> String {
        nashiUnimplemented("StringProtocol.trimmingCharacters(in:)")
    }

    public func replacingCharacters<T, R>(in range: R, with replacement: T) -> String
    where T: StringProtocol, R: RangeExpression, R.Bound == String.Index {
        nashiUnimplemented("StringProtocol.replacingCharacters(in:with:)")
    }

    public func rangeOfCharacter(from aSet: CharacterSet, options mask: String.CompareOptions = [],
                                 range aRange: Range<Self.Index>? = nil) -> Range<Self.Index>? {
        nashiUnimplemented("StringProtocol.rangeOfCharacter(from:options:range:)")
    }

    public func padding<T>(toLength newLength: Int, withPad padString: T, startingAt padIndex: Int) -> String
    where T: StringProtocol {
        nashiUnimplemented("StringProtocol.padding(toLength:withPad:startingAt:)")
    }

    public func addingPercentEncoding(withAllowedCharacters allowedCharacters: CharacterSet) -> String? {
        nashiUnimplemented("StringProtocol.addingPercentEncoding(withAllowedCharacters:)")
    }

    public var removingPercentEncoding: String? {
        nashiUnimplemented("StringProtocol.removingPercentEncoding")
    }

    public func caseInsensitiveCompare<T>(_ aString: T) -> ComparisonResult where T: StringProtocol {
        nashiUnimplemented("StringProtocol.caseInsensitiveCompare(_:)")
    }

    public func compare<T>(_ aString: T, options mask: String.CompareOptions = [], range: Range<Self.Index>? = nil,
                           locale: Locale? = nil) -> ComparisonResult where T: StringProtocol {
        nashiUnimplemented("StringProtocol.compare(_:options:range:locale:)")
    }

    public func commonPrefix<T>(with aString: T, options: String.CompareOptions = []) -> String
    where T: StringProtocol {
        nashiUnimplemented("StringProtocol.commonPrefix(with:options:)")
    }

    public func folding(options: String.CompareOptions = [], locale: Locale?) -> String {
        nashiUnimplemented("StringProtocol.folding(options:locale:)")
    }

    public func lengthOfBytes(using encoding: String.Encoding) -> Int {
        nashiUnimplemented("StringProtocol.lengthOfBytes(using:)")
    }

    public func maximumLengthOfBytes(using encoding: String.Encoding) -> Int {
        nashiUnimplemented("StringProtocol.maximumLengthOfBytes(using:)")
    }

    public func canBeConverted(to encoding: String.Encoding) -> Bool {
        nashiUnimplemented("StringProtocol.canBeConverted(to:)")
    }

    public func appending(_ other: some StringProtocol) -> String {
        nashiUnimplemented("StringProtocol.appending(_:)")
    }

    public func enumerateLines(invoking body: @escaping (String, inout Bool) -> Void) {
        nashiUnimplemented("StringProtocol.enumerateLines(invoking:)")
    }

    public var decomposedStringWithCanonicalMapping: String {
        nashiUnimplemented("StringProtocol.decomposedStringWithCanonicalMapping")
    }

    public var precomposedStringWithCanonicalMapping: String {
        nashiUnimplemented("StringProtocol.precomposedStringWithCanonicalMapping")
    }

    public var decomposedStringWithCompatibilityMapping: String {
        nashiUnimplemented("StringProtocol.decomposedStringWithCompatibilityMapping")
    }

    public var precomposedStringWithCompatibilityMapping: String {
        nashiUnimplemented("StringProtocol.precomposedStringWithCompatibilityMapping")
    }

    public func enumerateSubstrings<R>(in range: R, options opts: String.EnumerationOptions = [],
                                       _ body: @escaping (String?, Range<Self.Index>, Range<Self.Index>, inout Bool) -> Void)
    where R: RangeExpression, R.Bound == String.Index {
        nashiUnimplemented("StringProtocol.enumerateSubstrings(in:options:_:)")
    }

    public func applyingTransform(_ transform: StringTransform, reverse: Bool) -> String? {
        nashiUnimplemented("StringProtocol.applyingTransform(_:reverse:)")
    }
}

extension String {
    public init(format: String, locale: Locale?, _ args: any CVarArg...) {
        nashiUnimplemented("String.init(format:locale:_:)")
    }

    public init(format: String, locale: Locale?, arguments: [any CVarArg]) {
        nashiUnimplemented("String.init(format:locale:arguments:)")
    }
}
