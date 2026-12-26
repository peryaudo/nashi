// SPDX-License-Identifier: Apache-2.0

// The natural size of a resizable system symbol: docs/spec/SwiftUI/SymbolImages.md, U8.
import Foundation
import CoreGraphics

/// Read by SwiftUI alone. Outside the recorded domain it follows the size rule of UIKit/SymbolLookup.
package enum SymbolNaturalSize {
    private static let cache = Cache()

    private final class Cache: @unchecked Sendable {
        let lock = NSLock()
        var read: [String: SymbolRecording] = [:]

        func of(_ name: String) -> SymbolRecording? {
            lock.lock()
            defer { lock.unlock() }
            if let made = read[name] { return made }
            guard let text = nashiSymbolNaturalSizes[name] ?? nashiSymbolNaturalSizesFromApps[name]
                ?? nashiSymbolNaturalSizesCommon[name] else { return nil }
            let made = SymbolRecording(text, fields: 2)
            read[name] = made
            return made
        }
    }

    /// Nil for a name without a recorded size.
    package static func of(_ name: String, pointSize: CGFloat, weight: UIImage.SymbolWeight,
                           scale: UIImage.SymbolScale) -> CGSize? {
        guard let recording = cache.of(name) else { return nil }
        // Zero, negative and NaN point sizes are no point size.
        let points = pointSize > 0 ? Double(pointSize) : 17
        if points == .infinity { return CGSize(width: CGFloat.infinity, height: .infinity) }
        let entry = recording.values(pointSize: points, weight: min(max(weight.rawValue, 1), 9),
                                     scale: min(max(scale.rawValue, 1), 3))
        return CGSize(width: entry.w / 3, height: entry.h / 3)
    }
}
