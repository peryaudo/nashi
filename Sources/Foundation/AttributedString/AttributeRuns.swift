// SPDX-License-Identifier: Apache-2.0
// Effective ranges and edits, docs/spec/Foundation/NSAttributedString.md A, L, M, U9-U12, U34.

import ObjectiveC

// Swift keys compare canonically. Attribute lookup compares the actual spelling (U38).
internal typealias Attributes = [NSString: Any]

extension Attributes {
    init(keys: [NSAttributedString.Key: Any]) {
        self.init(uniqueKeysWithValues: keys.map { ($0.key.rawValue as NSString, $0.value) })
    }

    var keyed: [NSAttributedString.Key: Any] {
        var result: [NSAttributedString.Key: Any] = [:]
        for (name, value) in self {
            result[NSAttributedString.Key(name as String)] = value
        }
        return result
    }

    func matches(_ other: Attributes) -> Bool {
        count == other.count && allSatisfy { sameValue($0.value, other[$0.key]) }
    }
}

private func sameValue(_ lhs: Any?, _ rhs: Any?) -> Bool {
    guard let lhs, let rhs else { return lhs == nil && rhs == nil }
    if let object = lhs as? NSObject {
        return object.isEqual(rhs)
    }
    func equal<T: Equatable>(_ value: T) -> Bool {
        (rhs as? T) == value
    }
    if let value = lhs as? any Equatable { return equal(value) }
    return (lhs as AnyObject) === (rhs as AnyObject)
}

internal struct AttributeRuns {
    private struct Run {
        var end: Int
        let values: Attributes
    }

    // Adjacent equal dictionaries always share a run. The last end is the UTF-16 length.
    private var runs: [Run] = []

    init(length: Int, values: Attributes) {
        if length > 0 { runs = [Run(end: length, values: values)] }
    }

    private var length: Int { runs.last?.end ?? 0 }
    private func start(_ i: Int) -> Int { i == 0 ? 0 : runs[i - 1].end }

    private func index(at location: Int) -> Int {
        var low = 0, high = runs.count
        while low < high {
            let middle = low + (high - low) / 2
            if runs[middle].end <= location {
                low = middle + 1
            } else {
                high = middle
            }
        }
        return low
    }

    func lookup(at location: Int, expanding name: NSString? = nil, within limit: NSRange? = nil) -> (Attributes, NSRange) {
        if runs.isEmpty { return ([:], NSMakeRange(0, 0)) }
        let i = index(at: location)
        let values = runs[i].values
        var first = i, last = i
        if let name, let limit {
            let value = values[name]
            while start(first) > limit.location && sameValue(runs[first - 1].values[name], value) {
                first -= 1
            }
            while runs[last].end < NSMaxRange(limit) && sameValue(runs[last + 1].values[name], value) {
                last += 1
            }
        }
        let range = NSMakeRange(start(first), runs[last].end - start(first))
        return (values, limit.map { NSIntersectionRange(range, $0) } ?? range)
    }

    func matches(_ other: AttributeRuns) -> Bool {
        runs.count == other.runs.count && zip(runs, other.runs).allSatisfy {
            $0.end == $1.end && $0.values.matches($1.values)
        }
    }

    private mutating func append(length: Int, values: Attributes) {
        guard length > 0 else { return }
        let end = self.length + length
        if let last = runs.last, last.values.matches(values) {
            runs[runs.count - 1].end = end
        } else {
            runs.append(Run(end: end, values: values))
        }
    }

    func slice(_ span: Range<Int>, changing: (Attributes) -> Attributes = { $0 }) -> AttributeRuns {
        var result = AttributeRuns(length: 0, values: [:])
        var offset = span.lowerBound
        var i = index(at: offset)
        while offset < span.upperBound {
            let end = min(runs[i].end, span.upperBound)
            result.append(length: end - offset, values: changing(runs[i].values))
            offset = end
            i += 1
        }
        return result
    }

    // M2. Insertion inherits from the left if possible, otherwise from the right.
    func inherited(at span: Range<Int>) -> Attributes {
        if runs.isEmpty { return [:] }
        let source = span.isEmpty && span.lowerBound > 0 ? span.lowerBound - 1 : span.lowerBound
        return runs[index(at: source)].values
    }

    // Split only the two boundary runs. Include both neighbours so that removing
    // the last difference between runs joins them even across a deletion.
    // Value equality can read the owner, so compute the edit without exclusive access.
    func replacing(_ span: Range<Int>, with replacement: AttributeRuns) -> AttributeRuns {
        let first = span.lowerBound == 0 ? 0 : index(at: span.lowerBound - 1)
        let last = index(at: span.upperBound)
        let base = start(first)
        var part = AttributeRuns(length: 0, values: [:])
        if span.lowerBound > base {
            part.append(length: span.lowerBound - base, values: runs[first].values)
        }
        for i in replacement.runs.indices {
            let run = replacement.runs[i]
            part.append(length: run.end - replacement.start(i), values: run.values)
        }
        if last < runs.count {
            part.append(length: runs[last].end - span.upperBound, values: runs[last].values)
        }
        let after = min(last + 1, runs.count)
        let delta = replacement.length - span.count
        var result = self
        if delta != 0 {
            for i in after..<runs.count { result.runs[i].end += delta }
        }
        result.runs.replaceSubrange(first..<after, with: part.runs.map {
            Run(end: base + $0.end, values: $0.values)
        })
        return result
    }
}
