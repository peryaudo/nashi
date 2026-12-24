// SPDX-License-Identifier: Apache-2.0

// The size rule of docs/spec/UIKit/SymbolLookup.md, "Sizes on the target": the recorded values on
// the closed domain, a line between the recorded sizes of the name outside it. Everything here is
// in pixels of the scale-3 image. It needs Foundation alone, so `SymbolRecordingSourcesTests`
// builds it beside the data.
import Foundation

/// The values of one image, in pixels.
struct SymbolEntry: Equatable {
    var w, h, top, left, bottom, right, base: Double

    /// Each of the seven values `fraction` of the way to `other`'s, rounded to a pixel.
    func toward(_ other: SymbolEntry, _ fraction: Double) -> SymbolEntry {
        func mix(_ a: Double, _ b: Double) -> Double { (a + (b - a) * fraction + 0.5).rounded(.down) }
        return SymbolEntry(w: max(mix(w, other.w), 0), h: max(mix(h, other.h), 0), top: mix(top, other.top),
                           left: mix(left, other.left), bottom: mix(bottom, other.bottom),
                           right: mix(right, other.right), base: mix(base, other.base))
    }
}

/// What the oracle records of one name, as `nashiSymbolSizes` writes it.
struct SymbolRecording: Hashable, Sendable {
    static let textStylePoints: [Double] = [11, 12, 13, 15, 16, 20, 22, 28, 34]
    static let textStyleWeights = [4, 6, 7]
    static let wholePoints: [Double] = (8...100).map { Double($0) }
    /// The entries of the four parts.
    private static let counts = [27, 27, 81, 93]

    /// Seven values for each entry, the parts one after the other.
    private let values: [Int32]

    init(_ text: String) {
        let parts = text.utf8.split(separator: UInt8(ascii: "|"), omittingEmptySubsequences: false)
        var values: [Int32] = []
        values.reserveCapacity(Self.counts.reduce(0, +) * 7)
        guard parts.count == Self.counts.count else { fatalError("SymbolRecording: not four parts: \(text)") }
        for (part, count) in zip(parts, Self.counts) {
            let entries = part.split(separator: UInt8(ascii: ","), omittingEmptySubsequences: false)
            guard entries.count == count else { fatalError("SymbolRecording: not \(count) entries: \(entries.count)") }
            for entry in entries {
                let fields = entry.split(separator: UInt8(ascii: " "), omittingEmptySubsequences: false)
                guard fields.count == 7 else { fatalError("SymbolRecording: not seven values in \(text)") }
                for field in fields {
                    guard let value = Int32(String(decoding: field, as: UTF8.self)) else {
                        fatalError("SymbolRecording: not a number in \(text)")
                    }
                    values.append(value)
                }
            }
        }
        self.values = values
    }

    /// The values at 17 and at 100 points, under every weight and scale.
    var atBodyAndHundred: ArraySlice<Int32> { values[..<(54 * 7)] }

    /// The recorded values under a weight (1 to 9) and scale (1 to 3), or nil outside the domain.
    func entry(pointSize: Double, weight: Int, scale: Int) -> SymbolEntry? {
        let variant = (weight - 1) * 3 + scale - 1
        if pointSize == 17 { return entry(variant) }
        if pointSize == 100 { return entry(27 + variant) }
        if let size = Self.textStylePoints.firstIndex(of: pointSize),
           let heft = Self.textStyleWeights.firstIndex(of: weight) {
            return entry(54 + (size * 3 + heft) * 3 + scale - 1)
        }
        if weight == 4, scale == 2, let size = Self.wholePoints.firstIndex(of: pointSize) { return entry(135 + size) }
        return nil
    }

    /// The point sizes recorded under a weight and scale, in order.
    static func pointSizes(weight: Int, scale: Int) -> [Double] {
        var sizes: Set<Double> = [17, 100]
        if textStyleWeights.contains(weight) { sizes.formUnion(textStylePoints) }
        if weight == 4, scale == 2 { sizes.formUnion(wholePoints) }
        return sizes.sorted()
    }

    /// The values at a positive finite point size: recorded, or else on the line through the two
    /// neighbors, and outside the recorded sizes on the line through the smallest and the largest.
    func values(pointSize: Double, weight: Int, scale: Int) -> SymbolEntry {
        // Beyond this the products overflow.
        let pointSize = min(pointSize, 1e300)
        if let recorded = entry(pointSize: pointSize, weight: weight, scale: scale) { return recorded }
        let sizes = Self.pointSizes(weight: weight, scale: scale)
        var (low, high) = (sizes[0], sizes[sizes.count - 1])
        if pointSize > low, pointSize < high, let above = sizes.firstIndex(where: { $0 > pointSize }) {
            (low, high) = (sizes[above - 1], sizes[above])
        }
        let first = entry(pointSize: low, weight: weight, scale: scale)!
        return first.toward(entry(pointSize: high, weight: weight, scale: scale)!, (pointSize - low) / (high - low))
    }

    private func entry(_ index: Int) -> SymbolEntry {
        let v = values[(index * 7)..<(index * 7 + 7)].map(Double.init)
        return SymbolEntry(w: v[0], h: v[1], top: v[2], left: v[3], bottom: v[4], right: v[5], base: v[6])
    }
}

/// The recordings asked for, each read once.
final class SymbolRecordings: @unchecked Sendable {
    static let shared = SymbolRecordings()
    private let lock = NSLock()
    private var read: [String: SymbolRecording] = [:]

    /// Whether the recordings answer the name with an image; nil where they do not know it.
    static func recorded(_ name: String) -> Bool? {
        if let size = nashiSymbolSizes[name] { return !size.isEmpty }
        if namesWithImage.contains(name[...]) { return true }
        return namesWithoutImage.contains(name[...]) || isSuffixAsked(name) ? false : nil
    }

    /// Whether `name` is an entry of ThirdParty/effective-tld-names that UIKit/SymbolNames asked about:
    /// one of runs of a to z and digits joined by periods. The other entries were not asked.
    private static func isSuffixAsked(_ name: String) -> Bool {
        let shaped = name.unicodeScalars.split(separator: ".", omittingEmptySubsequences: false).allSatisfy {
            !$0.isEmpty && $0.allSatisfy { ("a"..."z").contains($0) || ("0"..."9").contains($0) }
        }
        return shaped && suffixes.contains(name)
    }

    private static let suffixes = Set(ETLD_NAMES_LIST)

    private static let namesWithImage = Set(nashiSymbolNamesWithImage.split(separator: "\n"))
    private static let namesWithoutImage = Set(nashiSymbolNamesWithoutImage.split(separator: "\n"))

    /// Nil for a name without a recorded size.
    func of(_ name: String) -> SymbolRecording? {
        lock.lock()
        defer { lock.unlock() }
        if let made = read[name] { return made }
        guard let text = nashiSymbolSizes[name], !text.isEmpty else { return nil }
        let made = SymbolRecording(text)
        read[name] = made
        return made
    }
}
