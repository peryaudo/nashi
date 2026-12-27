// SPDX-License-Identifier: Apache-2.0

// How much has been painted anew rather than taken from what was kept: docs/spec/SwiftUI/PictureCost.md.
import Glibc
internal import Synchronization

public final class NashiPaintCounts: Sendable {
    public enum Kind: Int, CaseIterable, Sendable {
        /// Pictures of SwiftUI's shapes rasterized.
        case shapes
        /// Pictures of SwiftUI's texts painted.
        case texts
        /// Shadows of layers blurred.
        case shadows
        /// Draws that sampled an image they scaled, turned or tiled.
        case images
    }

    private let counts = Mutex([Int](repeating: 0, count: Kind.allCases.count))

    public func add(_ kind: Kind) {
        counts.withLock { $0[kind.rawValue] += 1 }
    }

    /// With `NASHI_PAINT_COUNTS` in the environment, writes to standard error what has been painted
    /// since the program started, after a picture of the screen.
    public func report() {
        guard getenv("NASHI_PAINT_COUNTS") != nil else { return }
        let line = counts.withLock { counts in
            "nashi: painted " + Kind.allCases.map { "\($0)=\(counts[$0.rawValue])" }.joined(separator: " ") + "\n"
        }
        _ = line.withCString { write(2, $0, strlen($0)) }
    }
}

public let nashiPaintCounts = NashiPaintCounts()
