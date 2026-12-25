// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

/// The advances iOS gives Japanese text in the system font, as fractions of the point size:
/// a base width of the character's class plus a tracking that all classes share
/// (docs/spec/UIKit/system-font-fallback.md, "The advance rule").
struct JapaneseAdvances: Hashable {
    /// In the units of each class.
    let tracking: Int
    /// Whether the size takes the smaller optical variant of the full-width forms.
    let isSmall: Bool

    // Point size and tracking; between two of them the tracking is interpolated and rounded down.
    private static let knots: [(size: CGFloat, tracking: CGFloat)] = [
        (11, 0), (13, -2), (16, -2), (17, -3), (20, -3), (22, -9), (28, -9), (33, -14), (36, -14),
        (37, -15), (39, -15), (40, -16), (43, -16), (44, -17), (46, -17), (47, -18),
    ]

    init(pointSize: CGFloat) {
        isSmall = pointSize < 20
        var (lower, tracking) = Self.knots[0]
        for knot in Self.knots.dropFirst() {
            guard pointSize > lower else { break }
            if pointSize < knot.size {
                // The product before the quotient keeps a whole result exact.
                tracking += (knot.tracking - tracking) * (pointSize - lower) / (knot.size - lower)
                break
            }
            (lower, tracking) = knot
        }
        self.tracking = Int(tracking.rounded(.down))
    }

    /// The advance in ems, or nil for a character whose advance is the face's own.
    func advance(_ scalar: UInt32) -> CGFloat? {
        let base: Int
        let units: Int
        switch scalar {
        // Hiragana and katakana.
        case 0x3040...0x30FF: (base, units) = (2070, 2179)
        // Halfwidth katakana and its middle dot.
        case 0xFF65...0xFF9F: (base, units) = (1046, 2179)
        // Halfwidth punctuation.
        case 0xFF61...0xFF64: (base, units) = (522, isSmall ? 1028 : 1064)
        // Punctuation, ideographs and fullwidth forms.
        case 0x3000...0x303F, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xF900...0xFAFF,
             0xFF01...0xFF60, 0xFFE0...0xFFE6, 0x20000...0x3FFFF:
            (base, units) = (1022, isSmall ? 1028 : 1064)
        default: return nil
        }
        return CGFloat(base + tracking) / CGFloat(units)
    }
}
