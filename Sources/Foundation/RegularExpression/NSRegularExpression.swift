// SPDX-License-Identifier: Apache-2.0
// ICU matching and Foundation's option, callback and template rules.
// See docs/spec/Foundation/NSRegularExpression.md.

import ObjectiveC
import FoundationEssentials
internal import _FoundationICU
internal import NashiRuntime

internal let regexNotFound = NSRange(location: NSNotFound, length: 0)

@objc(NSRegularExpression)
open class NSRegularExpression: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private let compiled: OpaquePointer?
    private let originalPattern: String
    private let originalOptions: Options
    private let captureCount: Int

    public override init() {
        compiled = nil
        originalPattern = ""
        originalOptions = []
        captureCount = 0
        super.init()
    }

    public init(pattern: String, options: Options = []) throws {
        var flags: UInt32 = 0
        for (option, flag) in [
            (Options.caseInsensitive, UREGEX_CASE_INSENSITIVE),
            (.allowCommentsAndWhitespace, UREGEX_COMMENTS),
            (.dotMatchesLineSeparators, UREGEX_DOTALL),
            (.anchorsMatchLines, UREGEX_MULTILINE),
            (.useUnixLineSeparators, UREGEX_UNIX_LINES),
            (.useUnicodeWordBoundaries, UREGEX_UWORD),
        ] where options.contains(option) {
            flags |= UInt32(flag.rawValue)
        }
        // The escaped pattern still uses the other compilation options (memo O8).
        let compiledPattern = options.contains(.ignoreMetacharacters)
            ? Self.escapePattern(pattern)
            : pattern
        var status = U_ZERO_ERROR
        let units = Array(compiledPattern.utf16)
        let regex: OpaquePointer? = Int32(exactly: units.count).flatMap { length in
            guard length > 0 else { return nil }
            return units.withUnsafeBufferPointer { buffer in
                swift_uregex_open(buffer.baseAddress, length, flags, nil, &status)
            }
        }
        guard let regex, status.rawValue <= 0 else {
            if let regex { swift_uregex_close(regex) }
            throw NSError(domain: NSCocoaErrorDomain, code: 2048, userInfo: ["NSInvalidValue": pattern])
        }
        compiled = regex
        originalPattern = pattern
        originalOptions = options
        captureCount = Int(swift_uregex_groupCount(regex, &status))
        super.init()
    }

    deinit {
        if let compiled { swift_uregex_close(compiled) }
    }

    @objc(initWithCoder:)
    public required convenience init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let pattern = coder.decodeObject(of: NSString.self, forKey: "NSPattern") else { return nil }
        let options = Options(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NSOptions")))
        do {
            try self.init(pattern: pattern as String, options: options)
        } catch {
            return nil
        }
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else {
            nashiUnimplemented("NSRegularExpression.encode(with:)")
        }
        coder.encode(pattern as NSString, forKey: "NSPattern")
        coder.encode(Int(bitPattern: options.rawValue), forKey: "NSOptions")
    }

    // docs/spec/Foundation/NSRegularExpression.md, C4 (c4_supports_secure_coding).
    open class var supportsSecureCoding: Bool { true }
    open var pattern: String { originalPattern }
    open var options: Options { originalOptions }
    open var numberOfCaptureGroups: Int { captureCount }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSRegularExpression else { return false }
        return originalOptions == other.originalOptions &&
            originalPattern.utf16.elementsEqual(other.originalPattern.utf16)
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(originalOptions.rawValue)
        for unit in originalPattern.utf16 { hasher.combine(unit) }
        return hasher.finalize()
    }

    open override var description: String {
        let identity = describe(self) as String
        return "\(identity) \(pattern) 0x\(String(options.rawValue, radix: 16))"
    }

    private static let reporting: MatchingOptions = [.reportProgress, .reportCompletion]

    open func numberOfMatches(in string: String, options: MatchingOptions = [], range: NSRange) -> Int {
        var count = 0
        enumerateMatches(in: string, options: options.subtracting(Self.reporting), range: range) { result, _, _ in
            if result != nil { count += 1 }
        }
        return count
    }

    open func enumerateMatches(in string: String, options: MatchingOptions = [], range: NSRange, using block: (NSTextCheckingResult?, MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let length = string.utf16.count
        precondition(range.location >= 0 && range.location != NSNotFound &&
                     range.location <= length && range.length >= 0 &&
                     range.length <= length - range.location, "Range or index out of bounds")
        guard let textLength = Int32(exactly: length) else {
            nashiUnimplemented("NSRegularExpression.enumerateMatches(in:options:range:using:)")
        }
        withoutActuallyEscaping(block) { callback in
            let reporting = RegexReporting(callback)
            guard let compiled else {
                if options.contains(.reportCompletion) { reporting.send(nil, .completed) }
                return
            }
            var status = U_ZERO_ERROR
            guard let matcher = swift_uregex_clone(compiled, &status) else {
                if options.contains(.reportCompletion) { reporting.send(nil, [.completed, .internalError]) }
                return
            }
            // ICU borrows the buffer. Close the matcher before releasing it.
            let text = Array(string.utf16) + [0]
            text.withUnsafeBufferPointer { buffer in
                defer { swift_uregex_close(matcher) }
                swift_uregex_setText(matcher, buffer.baseAddress, textLength, &status)
                let regionEnd = Int64(NSMaxRange(range))
                swift_uregex_setRegion64(matcher, Int64(range.location), regionEnd, &status)
                // ICU lookbehind already sees preceding text with opaque bounds,
                // as observed in m5_transparent_lookbehind.
                swift_uregex_useTransparentBounds(matcher, options.contains(.withTransparentBounds) ? 1 : 0, &status)
                swift_uregex_useAnchoringBounds(matcher, options.contains(.withoutAnchoringBounds) ? 0 : 1, &status)
                let anchored = options.contains(.anchored)
                let context = Unmanaged.passUnretained(reporting).toOpaque()
                if anchored {
                    // Stop ICU before it tries a later start, preserving the original region.
                    swift_uregex_setFindProgressCallback(matcher, { _, _ in 0 }, nil, &status)
                } else if options.contains(.reportProgress) {
                    swift_uregex_setFindProgressCallback(matcher, { context, _ in
                        regexProgress(context)
                    }, context, &status)
                }
                if options.contains(.reportProgress) {
                    swift_uregex_setMatchCallback(matcher, { context, _ in
                        regexProgress(context)
                    }, context, &status)
                }

                var anchorIndex = range.location
                var completion: MatchingFlags = [.completed]
                while status.rawValue <= 0 {
                    let found = swift_uregex_findNext(matcher, &status) != 0
                    if reporting.stopped { return }
                    if anchored && status == U_REGEX_STOPPED_BY_CALLER { status = U_ZERO_ERROR }
                    guard status.rawValue <= 0 else { break }
                    var flags: MatchingFlags = []
                    if swift_uregex_hitEnd(matcher, &status) != 0 { flags.insert(.hitEnd) }
                    if swift_uregex_requireEnd(matcher, &status) != 0 { flags.insert(.requiredEnd) }
                    if anchored {
                        completion = flags.union(.completed)
                    } else {
                        completion.formUnion(flags)
                    }
                    guard found else { break }
                    // ICU can find a later line start before calling the progress callback.
                    if anchored && swift_uregex_start64(matcher, 0, &status) > Int64(anchorIndex) {
                        break
                    }

                    let ranges = (0...captureCount).map { index -> NSRange in
                        let start = Int(swift_uregex_start64(matcher, Int32(index), &status))
                        let end = Int(swift_uregex_end64(matcher, Int32(index), &status))
                        return start < 0 ? regexNotFound : NSRange(location: start, length: end - start)
                    }
                    guard status.rawValue <= 0 else { break }
                    reporting.send(regexResult(ranges, self), flags)
                    if reporting.stopped { return }
                    if anchored { anchorIndex = NSMaxRange(ranges[0]) }
                }
                if options.contains(.reportCompletion) {
                    if status.rawValue > 0 { completion.insert(.internalError) }
                    reporting.send(nil, completion)
                }
            }
        }
    }

    open func matches(in string: String, options: MatchingOptions = [], range: NSRange) -> [NSTextCheckingResult] {
        var matches: [NSTextCheckingResult] = []
        enumerateMatches(in: string, options: options.subtracting(Self.reporting), range: range) { result, _, _ in
            if let result { matches.append(result) }
        }
        return matches
    }

    open func firstMatch(in string: String, options: MatchingOptions = [], range: NSRange) -> NSTextCheckingResult? {
        var match: NSTextCheckingResult?
        enumerateMatches(in: string, options: options.subtracting(Self.reporting), range: range) { result, _, stop in
            if let result {
                match = result
                stop.pointee = true
            }
        }
        return match
    }

    open func rangeOfFirstMatch(in string: String, options: MatchingOptions = [], range: NSRange) -> NSRange {
        var first = regexNotFound
        enumerateMatches(in: string, options: options.subtracting(Self.reporting), range: range) { result, _, stop in
            if let result {
                first = result.range
                stop.pointee = true
            }
        }
        return first
    }

    open func replaceMatches(in string: NSMutableString, options: MatchingOptions = [], range: NSRange, withTemplate templ: String) -> Int {
        let original = string as String
        let results = matches(in: original, options: options, range: range)
        var offset = 0
        for result in results {
            let replacement = replacementString(for: result, in: string as String, offset: offset, template: templ)
            let adjustedRange = NSRange(location: result.range.location + offset, length: result.range.length)
            string.replaceCharacters(in: adjustedRange, with: replacement)
            offset += replacement.utf16.count - adjustedRange.length
        }
        return results.count
    }

    open func stringByReplacingMatches(in string: String, options: MatchingOptions = [], range: NSRange, withTemplate templ: String) -> String {
        let source = string as NSString
        var cursor = 0
        var output = ""
        for result in matches(in: string, options: options, range: range) {
            output += source.substring(with: NSRange(location: cursor, length: result.range.location - cursor))
            output += replacementString(for: result, in: string, offset: 0, template: templ)
            cursor = NSMaxRange(result.range)
        }
        output += source.substring(from: cursor)
        return output
    }

    open class func escapedTemplate(for string: String) -> String {
        escape(string, metacharacters: "$\\")
    }

    open class func escapedPattern(for string: String) -> String {
        escapePattern(string)
    }

    private static func escapePattern(_ string: String) -> String {
        escape(string, metacharacters: "*?+[(){}^$|\\./")
    }

    private static func escape(_ string: String, metacharacters: String) -> String {
        var output = String.UnicodeScalarView()
        for scalar in string.unicodeScalars {
            if metacharacters.unicodeScalars.contains(scalar) { output.append("\\") }
            output.append(scalar)
        }
        return String(output)
    }

    open func replacementString(for result: NSTextCheckingResult, in string: String, offset: Int, template templ: String) -> String {
        let source = string as NSString
        let maxDigits = String(max(0, result.numberOfRanges - 1)).count
        var scalars = templ.unicodeScalars.makeIterator()
        var current = scalars.next()
        var output = ""
        while let scalar = current {
            current = scalars.next()
            if scalar == "\\" {
                if let escaped = current { output.unicodeScalars.append(escaped) }
                current = scalars.next()
            } else if scalar == "$", let digit = current, (48...57).contains(digit.value) {
                var index = 0
                for _ in 0..<maxDigits {
                    guard let digit = current, (48...57).contains(digit.value) else { break }
                    index = index * 10 + Int(digit.value - 48)
                    current = scalars.next()
                }
                if index < result.numberOfRanges {
                    let range = result.range(at: index)
                    if range.location != NSNotFound {
                        output += source.substring(with: NSRange(location: range.location + offset, length: range.length))
                    }
                }
            } else {
                output.unicodeScalars.append(scalar)
            }
        }
        return output
    }

    internal func groupIndex(named name: String) -> Int? {
        guard let compiled, !name.isEmpty else { return nil }
        var status = U_ZERO_ERROR
        let index = Array(name.utf16).withUnsafeBufferPointer {
            swift_uregex_groupNumberFromName(compiled, $0.baseAddress, Int32($0.count), &status)
        }
        return status.rawValue <= 0 && index > 0 ? Int(index) : nil
    }
}

private final class RegexReporting {
    private let block: (NSTextCheckingResult?, NSRegularExpression.MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void
    private(set) var stopped = false

    init(_ block: @escaping (NSTextCheckingResult?, NSRegularExpression.MatchingFlags, UnsafeMutablePointer<ObjCBool>) -> Void) {
        self.block = block
    }

    func send(_ result: NSTextCheckingResult?, _ flags: NSRegularExpression.MatchingFlags) {
        var stop: ObjCBool = false
        block(result, flags, &stop)
        stopped = stop.boolValue
    }
}

private func regexProgress(_ context: UnsafeRawPointer?) -> Int8 {
    let reporting = Unmanaged<RegexReporting>.fromOpaque(context!).takeUnretainedValue()
    reporting.send(nil, .progress)
    return reporting.stopped ? 0 : 1
}

extension NSRegularExpression {
    @frozen
    public struct Options: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var caseInsensitive: NSRegularExpression.Options { Self(rawValue: 1 << 0) }

        public static var allowCommentsAndWhitespace: NSRegularExpression.Options { Self(rawValue: 1 << 1) }

        public static var ignoreMetacharacters: NSRegularExpression.Options { Self(rawValue: 1 << 2) }

        public static var dotMatchesLineSeparators: NSRegularExpression.Options { Self(rawValue: 1 << 3) }

        public static var anchorsMatchLines: NSRegularExpression.Options { Self(rawValue: 1 << 4) }

        public static var useUnixLineSeparators: NSRegularExpression.Options { Self(rawValue: 1 << 5) }

        public static var useUnicodeWordBoundaries: NSRegularExpression.Options { Self(rawValue: 1 << 6) }
    }
}

extension NSRegularExpression {
    @frozen
    public struct MatchingOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var reportProgress: NSRegularExpression.MatchingOptions { Self(rawValue: 1 << 0) }

        public static var reportCompletion: NSRegularExpression.MatchingOptions { Self(rawValue: 1 << 1) }

        public static var anchored: NSRegularExpression.MatchingOptions { Self(rawValue: 1 << 2) }

        public static var withTransparentBounds: NSRegularExpression.MatchingOptions { Self(rawValue: 1 << 3) }

        public static var withoutAnchoringBounds: NSRegularExpression.MatchingOptions { Self(rawValue: 1 << 4) }
    }
}

extension NSRegularExpression {
    @frozen
    public struct MatchingFlags: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static var progress: NSRegularExpression.MatchingFlags { Self(rawValue: 1 << 0) }

        public static var completed: NSRegularExpression.MatchingFlags { Self(rawValue: 1 << 1) }

        public static var hitEnd: NSRegularExpression.MatchingFlags { Self(rawValue: 1 << 2) }

        public static var requiredEnd: NSRegularExpression.MatchingFlags { Self(rawValue: 1 << 3) }

        public static var internalError: NSRegularExpression.MatchingFlags { Self(rawValue: 1 << 4) }
    }
}
