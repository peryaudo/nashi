// SPDX-License-Identifier: Apache-2.0
// The form both IndexSet and NSIndexSet hold a set in: its maximal ranges, ascending, neither
// overlapping nor adjacent (docs/spec/Foundation/IndexSet.md, "Ranges inside the set";
// docs/spec/Foundation/NSIndexSet.md, E5 and M2), and the two changes of that form.

extension Array where Element == Range<Int> {
    /// The position of the first range whose upper bound lies above `value`.
    internal func firstRange(endingAfter value: Int) -> Int {
        var low = 0
        var high = count
        while low < high {
            let mid = (low + high) / 2
            if self[mid].upperBound > value {
                high = mid
            } else {
                low = mid + 1
            }
        }
        return low
    }

    /// The ranges that overlap or touch the new one merge with it.
    internal mutating func insertRange(_ range: Range<Int>) {
        if range.isEmpty { return }
        var first = firstRange(endingAfter: range.lowerBound)
        if first > 0 && self[first - 1].upperBound == range.lowerBound {
            first -= 1
        }
        var end = first
        var lower = range.lowerBound
        var upper = range.upperBound
        while end < count && self[end].lowerBound <= range.upperBound {
            lower = Swift.min(lower, self[end].lowerBound)
            upper = Swift.max(upper, self[end].upperBound)
            end += 1
        }
        replaceSubrange(first..<end, with: [lower..<upper])
    }

    internal mutating func removeRange(_ range: Range<Int>) {
        if range.isEmpty { return }
        let first = firstRange(endingAfter: range.lowerBound)
        var end = first
        var kept: [Range<Int>] = []
        while end < count && self[end].lowerBound < range.upperBound {
            let r = self[end]
            if r.lowerBound < range.lowerBound {
                kept.append(r.lowerBound..<range.lowerBound)
            }
            if r.upperBound > range.upperBound {
                kept.append(range.upperBound..<r.upperBound)
            }
            end += 1
        }
        replaceSubrange(first..<end, with: kept)
    }

    /// The parts of the ranges that lie in `window`, or all of them for nil.
    internal func clipped(to window: Range<Int>?) -> [Range<Int>] {
        guard let window else { return self }
        var parts: [Range<Int>] = []
        for i in firstRange(endingAfter: window.lowerBound)..<count {
            if self[i].lowerBound >= window.upperBound { break }
            let part = self[i].clamped(to: window)
            if !part.isEmpty {
                parts.append(part)
            }
        }
        return parts
    }
}
