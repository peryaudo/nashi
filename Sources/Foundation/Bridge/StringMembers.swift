// SPDX-License-Identifier: Apache-2.0
// Three members of the string types that the probes of other areas are written with, ahead of
// the areas Foundation/NSString and Foundation/String, which own them:
// https://developer.apple.com/documentation/foundation/nsstring/init(stringliteral:),
// https://developer.apple.com/documentation/swift/stringprotocol/replacingoccurrences(of:with:options:range:), and
// https://developer.apple.com/documentation/swift/stringprotocol/range(of:options:range:locale:).

import FoundationEssentials
internal import NashiRuntime

extension NSString: ExpressibleByStringLiteral {
    @nonobjc
    public required convenience init(stringLiteral value: StaticString) {
        self.init(string: value.description)
    }
}

extension StringProtocol {
    /// Every occurrence of `target` inside the range, taken from the start and without
    /// overlap, replaced. A character matches a character as `==` of Character says; an empty
    /// target occurs nowhere. Regular expressions use Swift Regex with
    /// scalar matching and Foundation replacement templates (Foundation/String, replacing_regex*).
    public func replacingOccurrences<Target, Replacement>(of target: Target, with replacement: Replacement, options: String.CompareOptions = [],
                                                          range searchRange: Range<Self.Index>? = nil) -> String where Target: StringProtocol, Replacement: StringProtocol {
        let range = searchRange ?? startIndex..<endIndex
        if options == .regularExpression ||
           options == [.regularExpression, .caseInsensitive] ||
           options == [.regularExpression, .anchored] {
            let replaced = replacingMatches(in: String(self[range]), of: String(target),
                                            with: String(replacement), options: options)
            return String(self[..<range.lowerBound]) + replaced + self[range.upperBound...]
        }
        guard options.isEmpty else {
            nashiUnimplemented("StringProtocol.replacingOccurrences(of:with:options:range:)")
        }
        let searched = Array(self[range])
        let wanted = Array(target)
        var result = String(self[..<range.lowerBound])
        var index = 0
        while index < searched.count {
            if !wanted.isEmpty, index + wanted.count <= searched.count, searched[index..<index + wanted.count].elementsEqual(wanted) {
                result += replacement
                index += wanted.count
            } else {
                result.append(searched[index])
                index += 1
            }
        }
        return result + self[range.upperBound...]
    }

    /// The first occurrence of `aString` inside the range, or with `.backwards` the last, or nil.
    /// A character matches a character as `==` of Character says; an empty string occurs nowhere.
    /// A search with another option or with a locale is not implemented.
    public func range<T>(of aString: T, options mask: String.CompareOptions = [], range searchRange: Range<Self.Index>? = nil,
                         locale: Locale? = nil) -> Range<Self.Index>? where T: StringProtocol {
        guard mask.isSubset(of: .backwards), locale == nil else {
            nashiUnimplemented("StringProtocol.range(of:options:range:locale:)")
        }
        let range = searchRange ?? startIndex..<endIndex
        guard !aString.isEmpty else {
            return nil
        }
        let backwards = mask.contains(.backwards)
        var start = backwards ? range.upperBound : range.lowerBound
        while start != (backwards ? range.lowerBound : range.upperBound) {
            if backwards { formIndex(before: &start) }
            var end = start
            var wanted = aString.startIndex
            while wanted < aString.endIndex, end < range.upperBound, self[end] == aString[wanted] {
                formIndex(after: &end)
                aString.formIndex(after: &wanted)
            }
            if wanted == aString.endIndex {
                return start..<end
            }
            if !backwards { formIndex(after: &start) }
        }
        return nil
    }
}

private func replacingMatches(in input: String, of pattern: String, with template: String,
                              options: String.CompareOptions) -> String {
    guard var regex = try? Regex(pattern).matchingSemantics(.unicodeScalar).wordBoundaryKind(.simple) else {
        return input
    }
    if options.contains(.caseInsensitive) {
        regex = regex.ignoresCase()
    }
    if options.contains(.anchored) {
        guard let match = input.prefixMatch(of: regex) else { return input }
        return expand(template, for: match.output) + input[match.range.upperBound...]
    }
    return input.replacing(regex) { expand(template, for: $0.output) }
}

/// A backslash quotes the next character. $0 is the whole match, $1 and up are captures.
private func expand(_ template: String, for captures: AnyRegexOutput) -> String {
    var rest = template[...]
    var result = ""
    while let first = rest.popFirst() {
        if first == "\\" {
            if let escaped = rest.popFirst() { result.append(escaped) }
        } else if first == "$", let next = rest.first, next.isASCII && next.isNumber {
            let digits = rest.prefix(String(captures.count - 1).count).prefix { $0.isASCII && $0.isNumber }
            if let index = Int(digits), index < captures.count, let value = captures[index].substring {
                result += value
            }
            rest = rest[digits.endIndex...]
        } else {
            result.append(first)
        }
    }
    return result
}
