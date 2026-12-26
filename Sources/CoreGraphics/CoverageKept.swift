// SPDX-License-Identifier: Apache-2.0

internal import Synchronization

/// The coverage of the last curved fills, so that a shape or a label that is drawn again as it was,
/// as on every frame of a screen that moves elsewhere, is rendered once.
enum CoverageKept {
    /// All that a curved shape's coverage follows from.
    struct Key: Equatable {
        let elements: [PathCore.Element]
        let width, height: Int
        let rule: CGPathFillRule
    }

    // Bounds on the memory kept, not observed limits.
    private static let largest = 1 << 20
    private static let capacity = 1 << 24
    private static let entries = 64

    private static let kept = Mutex<(entries: [(key: Key, coverage: [UInt8])], bytes: Int)>(([], 0))

    static func coverage(for key: Key, _ render: () -> [UInt8]) -> [UInt8] {
        let (bytes, overflow) = key.width.multipliedReportingOverflow(by: key.height)
        guard !overflow, bytes <= largest else { return render() }
        let found = kept.withLock { kept -> [UInt8]? in
            guard let index = kept.entries.lastIndex(where: { $0.key == key }) else { return nil }
            let entry = kept.entries.remove(at: index)
            kept.entries.append(entry)
            return entry.coverage
        }
        if let found { return found }
        let coverage = render()
        kept.withLock { kept in
            kept.entries.append((key, coverage))
            kept.bytes += coverage.count
            while kept.bytes > capacity || kept.entries.count > entries { kept.bytes -= kept.entries.removeFirst().coverage.count }
        }
        return coverage
    }
}
