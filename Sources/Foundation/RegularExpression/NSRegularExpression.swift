// SPDX-License-Identifier: Apache-2.0
// NSRegularExpression and the members of NSTextCheckingResult that regular expressions use
// (docs/spec/Foundation/NSRegularExpression.md, "What Nashi declares"). Declared from
// https://developer.apple.com/documentation/foundation/nsregularexpression,
// https://developer.apple.com/documentation/foundation/nstextcheckingresult and the pages of their
// members; every body is unimplemented.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSRegularExpression)
open class NSRegularExpression: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    public init(pattern: String, options: NSRegularExpression.Options = []) throws {
        nashiUnimplemented("NSRegularExpression.init(pattern:options:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSRegularExpression.init(coder:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSRegularExpression.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSRegularExpression.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSRegularExpression.supportsSecureCoding")
    }

    open var pattern: String {
        nashiUnimplemented("NSRegularExpression.pattern")
    }

    open var options: NSRegularExpression.Options {
        nashiUnimplemented("NSRegularExpression.options")
    }

    open var numberOfCaptureGroups: Int {
        nashiUnimplemented("NSRegularExpression.numberOfCaptureGroups")
    }

    open func numberOfMatches(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange) -> Int {
        nashiUnimplemented("NSRegularExpression.numberOfMatches(in:options:range:)")
    }

    open func enumerateMatches(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange, using block: (NSTextCheckingResult?, NSRegularExpression.MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void) {
        nashiUnimplemented("NSRegularExpression.enumerateMatches(in:options:range:using:)")
    }

    open func matches(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange) -> [NSTextCheckingResult] {
        nashiUnimplemented("NSRegularExpression.matches(in:options:range:)")
    }

    open func firstMatch(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange) -> NSTextCheckingResult? {
        nashiUnimplemented("NSRegularExpression.firstMatch(in:options:range:)")
    }

    open func rangeOfFirstMatch(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange) -> NSRange {
        nashiUnimplemented("NSRegularExpression.rangeOfFirstMatch(in:options:range:)")
    }

    open func replaceMatches(in string: NSMutableString, options: NSRegularExpression.MatchingOptions = [], range: NSRange, withTemplate templ: String) -> Int {
        nashiUnimplemented("NSRegularExpression.replaceMatches(in:options:range:withTemplate:)")
    }

    open func stringByReplacingMatches(in string: String, options: NSRegularExpression.MatchingOptions = [], range: NSRange, withTemplate templ: String) -> String {
        nashiUnimplemented("NSRegularExpression.stringByReplacingMatches(in:options:range:withTemplate:)")
    }

    open class func escapedTemplate(for string: String) -> String {
        nashiUnimplemented("NSRegularExpression.escapedTemplate(for:)")
    }

    open class func escapedPattern(for string: String) -> String {
        nashiUnimplemented("NSRegularExpression.escapedPattern(for:)")
    }

    open func replacementString(for result: NSTextCheckingResult, in string: String, offset: Int, template templ: String) -> String {
        nashiUnimplemented("NSRegularExpression.replacementString(for:in:offset:template:)")
    }
}

extension NSRegularExpression {
    public struct Options: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt {
            nashiUnimplemented("NSRegularExpression.Options.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("NSRegularExpression.Options.init(rawValue:)")
        }

        public static var caseInsensitive: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.caseInsensitive")
        }

        public static var allowCommentsAndWhitespace: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.allowCommentsAndWhitespace")
        }

        public static var ignoreMetacharacters: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.ignoreMetacharacters")
        }

        public static var dotMatchesLineSeparators: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.dotMatchesLineSeparators")
        }

        public static var anchorsMatchLines: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.anchorsMatchLines")
        }

        public static var useUnixLineSeparators: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.useUnixLineSeparators")
        }

        public static var useUnicodeWordBoundaries: NSRegularExpression.Options {
            nashiUnimplemented("NSRegularExpression.Options.useUnicodeWordBoundaries")
        }
    }
}

extension NSRegularExpression {
    public struct MatchingOptions: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.init(rawValue:)")
        }

        public static var reportProgress: NSRegularExpression.MatchingOptions {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.reportProgress")
        }

        public static var reportCompletion: NSRegularExpression.MatchingOptions {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.reportCompletion")
        }

        public static var anchored: NSRegularExpression.MatchingOptions {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.anchored")
        }

        public static var withTransparentBounds: NSRegularExpression.MatchingOptions {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.withTransparentBounds")
        }

        public static var withoutAnchoringBounds: NSRegularExpression.MatchingOptions {
            nashiUnimplemented("NSRegularExpression.MatchingOptions.withoutAnchoringBounds")
        }
    }
}

extension NSRegularExpression {
    public struct MatchingFlags: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.init(rawValue:)")
        }

        public static var progress: NSRegularExpression.MatchingFlags {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.progress")
        }

        public static var completed: NSRegularExpression.MatchingFlags {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.completed")
        }

        public static var hitEnd: NSRegularExpression.MatchingFlags {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.hitEnd")
        }

        public static var requiredEnd: NSRegularExpression.MatchingFlags {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.requiredEnd")
        }

        public static var internalError: NSRegularExpression.MatchingFlags {
            nashiUnimplemented("NSRegularExpression.MatchingFlags.internalError")
        }
    }
}

@objc(NSTextCheckingResult)
open class NSTextCheckingResult: NSObject, NSCopying, NSSecureCoding {
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSTextCheckingResult.init(coder:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSTextCheckingResult.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSTextCheckingResult.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSTextCheckingResult.supportsSecureCoding")
    }

    open var range: NSRange {
        nashiUnimplemented("NSTextCheckingResult.range")
    }

    open var resultType: NSTextCheckingResult.CheckingType {
        nashiUnimplemented("NSTextCheckingResult.resultType")
    }

    open var numberOfRanges: Int {
        nashiUnimplemented("NSTextCheckingResult.numberOfRanges")
    }

    open func range(at idx: Int) -> NSRange {
        nashiUnimplemented("NSTextCheckingResult.range(at:)")
    }

    @available(iOS 11.0, *)
    open func range(withName name: String) -> NSRange {
        nashiUnimplemented("NSTextCheckingResult.range(withName:)")
    }

    open var regularExpression: NSRegularExpression? {
        nashiUnimplemented("NSTextCheckingResult.regularExpression")
    }

    open class func regularExpressionCheckingResult(ranges: NSRangePointer, count: Int, regularExpression: NSRegularExpression) -> NSTextCheckingResult {
        nashiUnimplemented("NSTextCheckingResult.regularExpressionCheckingResult(ranges:count:regularExpression:)")
    }
}

extension NSTextCheckingResult {
    public func adjustingRanges(offset: Int) -> NSTextCheckingResult {
        nashiUnimplemented("NSTextCheckingResult.adjustingRanges(offset:)")
    }
}

extension NSTextCheckingResult {
    public struct CheckingType: OptionSet, Sendable, BitwiseCopyable {
        public var rawValue: UInt64 {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.rawValue")
        }

        public init(rawValue: UInt64) {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.init(rawValue:)")
        }

        public static var orthography: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.orthography")
        }

        public static var spelling: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.spelling")
        }

        public static var grammar: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.grammar")
        }

        public static var date: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.date")
        }

        public static var address: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.address")
        }

        public static var link: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.link")
        }

        public static var quote: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.quote")
        }

        public static var dash: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.dash")
        }

        public static var replacement: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.replacement")
        }

        public static var correction: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.correction")
        }

        public static var regularExpression: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.regularExpression")
        }

        public static var phoneNumber: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.phoneNumber")
        }

        public static var transitInformation: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.transitInformation")
        }

        @available(iOS 8.0, *)
        public static var allCustomTypes: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.allCustomTypes")
        }

        @available(iOS 8.0, *)
        public static var allSystemTypes: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.allSystemTypes")
        }

        @available(iOS 8.0, *)
        public static var allTypes: NSTextCheckingResult.CheckingType {
            nashiUnimplemented("NSTextCheckingResult.CheckingType.allTypes")
        }
    }
}
