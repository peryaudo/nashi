// SPDX-License-Identifier: Apache-2.0

// What SwiftUI's fonts take from UIFont (docs/spec/SwiftUI/CustomFonts.md).

import Foundation

@_silgen_name("_NashiFontFace")
@usableFromInline
internal func nashiFontFace(_ font: UIFont) -> AnyObject { font.face }

/// A text style's font at another weight, which keeps the style's leading.
@_silgen_name("_NashiStyleFont")
@usableFromInline
internal func nashiStyleFont(_ base: UIFont, weight: UIFont.Weight, italic: Bool, monospacedDigits: Bool) -> UIFont {
    UIFont.system(size: base.pointSize, weight: weight, style: base.style, category: base.category,
                  italic: italic, design: monospacedDigits ? .monospacedDigits : .proportional)
}
