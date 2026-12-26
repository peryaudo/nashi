// SPDX-License-Identifier: Apache-2.0

// The natural size of a resizable system symbol: docs/spec/SwiftUI/SymbolImages.md, U8.
import Foundation
import CoreGraphics

/// Read by SwiftUI alone. Outside the recorded domain it follows the size rule of UIKit/SymbolLookup.
package enum SymbolNaturalSize {
    private static let cache = Cache()

    private struct Found {
        let recording: SymbolRecording
        let laidOut: Bool
    }

    private final class Cache: @unchecked Sendable {
        let lock = NSLock()
        var read: [String: Found] = [:]

        func of(_ name: String) -> Found? {
            lock.lock()
            defer { lock.unlock() }
            if let made = read[name] { return made }
            // The sizes of `FromApps` are what `sizeThatFits` answered, the others what a layout showed.
            let laidOut = nashiSymbolNaturalSizes[name] ?? nashiSymbolNaturalSizesCommon[name]
            guard let text = laidOut ?? nashiSymbolNaturalSizesFromApps[name] else { return nil }
            let made = Found(recording: SymbolRecording(text, fields: 2), laidOut: laidOut != nil)
            read[name] = made
            return made
        }
    }

    /// Nil for a name without a recorded size. A laid-out length that is not whole points comes a hair
    /// above its pixel, so that `sizeThatFits` of a hosting controller, which rounds up to a pixel,
    /// answers one more (docs/spec/UIKit/CommonSymbols.md, "Recorded").
    package static func of(_ name: String, pointSize: CGFloat, weight: UIImage.SymbolWeight,
                           scale: UIImage.SymbolScale) -> CGSize? {
        guard let found = cache.of(name) else { return nil }
        // Zero, negative and NaN point sizes are no point size.
        let points = pointSize > 0 ? Double(pointSize) : 17
        if points == .infinity { return CGSize(width: CGFloat.infinity, height: .infinity) }
        let entry = found.recording.values(pointSize: points, weight: min(max(weight.rawValue, 1), 9),
                                     scale: min(max(scale.rawValue, 1), 3))
        func length(_ pixels: Double) -> CGFloat {
            let points = pixels / 3
            return found.laidOut && points != points.rounded() ? points + 1e-9 : points
        }
        return CGSize(width: length(entry.w), height: length(entry.h))
    }
}
