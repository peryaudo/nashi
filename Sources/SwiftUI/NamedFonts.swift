// SPDX-License-Identifier: Apache-2.0

import UIKit

extension Font {
    // The face of `custom` (docs/spec/SwiftUI/NamedSystemFonts.md R4, R6). Nil takes the system
    // font: by its family name, or for an unknown name with a weight or a style.
    static func nashiNamedFont(_ name: String, size: CGFloat, plain: Bool) -> UIFont? {
        guard name != ".AppleSystemUIFont" else { return nil }
        return UIFont(name: name, size: size) ?? (plain ? UIFont(name: ".NashiUnknownFontName", size: size) : nil)
    }
}
