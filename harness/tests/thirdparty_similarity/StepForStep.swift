// SPDX-License-Identifier: Apache-2.0
// Written for tools/thirdparty-similarity: `add(_:)` does what `addFrom:to:` of interval-list.mm
// does, step for step, as a reader of that file would write it in Swift.
import Foundation

/// Positions that are selected, kept as sorted ranges that do not touch.
struct SelectedRanges {
    private struct Bounds {
        var start: Int
        var end: Int
    }

    private var ranges: [Bounds] = []
    private(set) var count = 0

    var isEmpty: Bool { ranges.isEmpty }

    /// Selects the positions of the range and says whether one of them was not selected.
    @discardableResult
    mutating func add(_ range: Range<Int>) -> Bool {
        var start = range.lowerBound
        var end = range.upperBound
        guard start < end else {
            return false
        }
        // Binary search for the first range that reaches the new one.
        var bottom = 0
        var top = ranges.count
        while bottom < top {
            let center = bottom + (top - bottom) / 2
            if ranges[center].end < start {
                bottom = center + 1
            } else {
                top = center
            }
        }
        let firstIndex = bottom
        var endIndex = firstIndex
        var alreadySelected = 0
        while endIndex < ranges.count && ranges[endIndex].start <= end {
            let existing = ranges[endIndex]
            if existing.start < start {
                start = existing.start
            }
            if existing.end > end {
                end = existing.end
            }
            alreadySelected += existing.end - existing.start
            endIndex += 1
        }
        if endIndex == firstIndex {
            ranges.insert(Bounds(start: start, end: end), at: firstIndex)
        } else if endIndex - firstIndex > 1 {
            ranges.removeSubrange((firstIndex + 1)..<endIndex)
        }
        ranges[firstIndex].start = start
        ranges[firstIndex].end = end
        count = count + (end - start) - alreadySelected
        return alreadySelected != end - start
    }

    func forEachRange(_ body: (Range<Int>) -> Void) {
        for bounds in ranges {
            body(bounds.start..<bounds.end)
        }
    }
}
