// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

// The system font by its family name, which an app reads to ask for it again
// (docs/spec/SwiftUI/NamedSystemFonts.md R4).
extension UIFont {
    private static let systemFamilyName = ".AppleSystemUIFont"

    static func nashiSystemFont(named name: String, size: CGFloat) -> UIFont? {
        name == systemFamilyName ? .systemFont(ofSize: size < 0 ? 12 : size) : nil
    }

    var nashiSystemFamily: String? {
        nashiIsSystem && fontName.hasPrefix("NashiSystemFont-") ? Self.systemFamilyName : nil
    }
}
