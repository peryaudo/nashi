// SPDX-License-Identifier: Apache-2.0
// Regular expression results, from docs/spec/Foundation/NSRegularExpression.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSTextCheckingResult)
open class NSTextCheckingResult: NSObject, NSCopying, NSSecureCoding {
    private let ranges: [NSRange]
    private let expression: NSRegularExpression?

    public override init() {
        ranges = []
        expression = nil
        super.init()
    }

    fileprivate init(ranges: [NSRange], expression: NSRegularExpression) {
        self.ranges = ranges
        self.expression = expression
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let expression = coder.decodeObject(of: NSRegularExpression.self, forKey: "NSRegularExpression") else { return nil }
        let decodedRanges = coder.containsValue(forKey: "NSRangeArray")
            ? Self.decodeBoxedRanges(coder) : Self.decodeLegacyRanges(coder)
        guard let decodedRanges else { return nil }
        ranges = decodedRanges
        self.expression = expression
        super.init()
    }

    private static func decodeBoxedRanges(_ coder: NSCoder) -> [NSRange]? {
        guard coder.containsValue(forKey: "NSRangeLocation"),
              coder.containsValue(forKey: "NSRangeLength"),
              let boxes = coder.decodeObject(of: [NSArray.self, NSMutableArray.self, NSValue.self], forKey: "NSRangeArray") as? NSArray,
              boxes.count > 0 else { return nil }
        let match = NSRange(location: coder.decodeInteger(forKey: "NSRangeLocation"),
                            length: coder.decodeInteger(forKey: "NSRangeLength"))
        var ranges: [NSRange] = []
        ranges.reserveCapacity(boxes.count)
        for index in 0..<boxes.count {
            guard let box = boxes.object(at: index) as? NSValue,
                  let range = box.value(of: NSRange.self) else { return nil }
            ranges.append(range)
        }
        guard ranges[0] == match else { return nil }
        return ranges
    }

    private static func decodeLegacyRanges(_ coder: NSCoder) -> [NSRange]? {
        guard let data = coder.decodeObject(of: NSData.self, forKey: "NSRanges") else { return nil }
        let bytes = data as Data
        let componentSize = MemoryLayout<Int64>.size
        let stride = 2 * componentSize
        guard !bytes.isEmpty, bytes.count.isMultiple(of: stride) else { return nil }
        return bytes.withUnsafeBytes { buffer in
            Swift.stride(from: 0, to: buffer.count, by: stride).map { index in
                let location = Int64(littleEndian: buffer.loadUnaligned(fromByteOffset: index, as: Int64.self))
                let length = Int64(littleEndian: buffer.loadUnaligned(fromByteOffset: index + componentSize, as: Int64.self))
                return NSRange(location: Int(location), length: Int(length))
            }
        }
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else {
            nashiUnimplemented("NSTextCheckingResult.encode(with:)")
        }
        coder.encode(expression, forKey: "NSRegularExpression")
        guard let match = ranges.first else { return }
        coder.encode(match.location, forKey: "NSRangeLocation")
        coder.encode(match.length, forKey: "NSRangeLength")
        coder.encode(NSMutableArray(array: ranges.map(NSValue.init(range:))), forKey: "NSRangeArray")
    }

    open class var supportsSecureCoding: Bool { true }
    open var range: NSRange {
        precondition(expression != nil, "An abstract NSTextCheckingResult has no range")
        return range(at: 0)
    }

    open var resultType: CheckingType {
        precondition(expression != nil, "An abstract NSTextCheckingResult has no result type")
        return .regularExpression
    }

    open var numberOfRanges: Int { expression == nil ? 1 : ranges.count }

    open func range(at idx: Int) -> NSRange {
        precondition(ranges.indices.contains(idx), "Range index out of bounds")
        return ranges[idx]
    }

    @available(iOS 11.0, *)
    open func range(withName name: String) -> NSRange {
        guard let index = expression?.groupIndex(named: name), index < numberOfRanges else {
            return regexNotFound
        }
        return range(at: index)
    }

    open var regularExpression: NSRegularExpression? { expression }

    open class func regularExpressionCheckingResult(ranges: NSRangePointer, count: Int, regularExpression: NSRegularExpression) -> NSTextCheckingResult {
        precondition(count >= 1, "A regular expression result must have at least one range")
        return regexResult(Array(UnsafeBufferPointer(start: ranges, count: count)), regularExpression)
    }
}

extension NSTextCheckingResult {
    public func adjustingRanges(offset: Int) -> NSTextCheckingResult {
        guard let expression = regularExpression else {
            nashiUnimplemented("NSTextCheckingResult.adjustingRanges(offset:)")
        }
        let adjusted = (0..<numberOfRanges).map { index in
            let range = range(at: index)
            guard range.location != NSNotFound else { return range }
            let (location, overflow) = range.location.addingReportingOverflow(offset)
            precondition(!overflow && location >= 0, "Invalid range offset")
            return NSRange(location: location, length: range.length)
        }
        return regexResult(adjusted, expression)
    }
}

@available(*, unavailable)
extension NSTextCheckingResult: @unchecked Sendable {}

@objc(NSRegularExpressionCheckingResult)
private class RegexCheckingResult: NSTextCheckingResult {}

@objc(NSSimpleRegularExpressionCheckingResult)
private final class SimpleRegexResult: RegexCheckingResult {
    override var description: String {
        let identity = describe(self) as String
        let matchRange = range
        return "\(identity){\(matchRange.location), \(matchRange.length)}{\(regularExpression!.description)}"
    }
}

internal func regexResult(_ ranges: [NSRange], _ expression: NSRegularExpression) -> NSTextCheckingResult {
    SimpleRegexResult(ranges: ranges, expression: expression)
}

extension NSTextCheckingResult {
    public struct CheckingType: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt64

        public init(rawValue: UInt64) {
            self.rawValue = rawValue
        }

        public static var orthography: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 0) }

        public static var spelling: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 1) }

        public static var grammar: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 2) }

        public static var date: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 3) }

        public static var address: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 4) }

        public static var link: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 5) }

        public static var quote: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 6) }

        public static var dash: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 7) }

        public static var replacement: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 8) }

        public static var correction: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 9) }

        public static var regularExpression: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 10) }

        public static var phoneNumber: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 11) }

        public static var transitInformation: NSTextCheckingResult.CheckingType { Self(rawValue: 1 << 12) }

        @available(iOS 8.0, *)
        public static var allCustomTypes: NSTextCheckingResult.CheckingType { Self(rawValue: UInt64.max << 32) }

        @available(iOS 8.0, *)
        public static var allSystemTypes: NSTextCheckingResult.CheckingType { Self(rawValue: UInt64(UInt32.max)) }

        @available(iOS 8.0, *)
        public static var allTypes: NSTextCheckingResult.CheckingType { Self(rawValue: UInt64.max) }
    }
}
