// SPDX-License-Identifier: Apache-2.0
// Written for tools/thirdparty-similarity: the job of interval-list.mm done by other steps.

/// Positions that are selected, kept as sorted ranges that do not touch.
struct MergedRanges {
    private var ranges: [Range<Int>] = []

    var count: Int { ranges.reduce(0) { $0 + $1.count } }

    /// Selects the positions of the range and says whether one of them was not selected.
    @discardableResult
    mutating func add(_ range: Range<Int>) -> Bool {
        if range.isEmpty || ranges.contains(where: { $0.lowerBound <= range.lowerBound && range.upperBound <= $0.upperBound }) {
            return false
        }
        let before = ranges.filter { $0.upperBound < range.lowerBound }
        let after = ranges.filter { $0.lowerBound > range.upperBound }
        let touching = ranges.dropFirst(before.count).dropLast(after.count)
        let start = min(range.lowerBound, touching.first?.lowerBound ?? range.lowerBound)
        let end = max(range.upperBound, touching.last?.upperBound ?? range.upperBound)
        ranges = before + [start..<end] + after
        return true
    }

    /// Takes the positions of the range out of the selection.
    mutating func remove(_ range: Range<Int>) {
        ranges = ranges.flatMap { existing -> [Range<Int>] in
            guard existing.overlaps(range) else { return [existing] }
            var kept: [Range<Int>] = []
            if existing.lowerBound < range.lowerBound { kept.append(existing.lowerBound..<range.lowerBound) }
            if range.upperBound < existing.upperBound { kept.append(range.upperBound..<existing.upperBound) }
            return kept
        }
    }
}
