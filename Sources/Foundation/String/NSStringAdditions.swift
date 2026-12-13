// SPDX-License-Identifier: Apache-2.0
// Two members ADR-0142 adds to the area (docs/spec/Foundation/NSString.md, D75 to D80).
// `localizedStringWithFormat(_:_:)` is declared from its page,
// https://developer.apple.com/documentation/foundation/nsstring/localizedstringwithformat(_:_:).
// `NSRange.init(_:in:)` has no documentation page; its signature is the one Apple's open source
// gave in the Foundation overlay of swiftlang/swift, tag swift-5.4-RELEASE,
// stdlib/public/Darwin/Foundation/NSRange.swift (PROMPT.md §2.3a).

import ObjectiveC
import FoundationEssentials

extension NSString {
    public class func localizedStringWithFormat(_ format: NSString, _ args: any CVarArg...) -> Self {
        let units = Array(String.filled(format as String, from: args, locale: .current).utf16)
        return self.init(characters: units, length: units.count)
    }
}

extension NSRange {
    public init<R: RangeExpression, S: StringProtocol>(_ region: R, in target: S)
    where R.Bound == S.Index {
        let bounds = region.relative(to: target)
        let lower = bounds.lowerBound.utf16Offset(in: target)
        let upper = bounds.upperBound.utf16Offset(in: target)
        self.init(location: lower, length: upper - lower)
    }
}
