// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
func probe_UIKit_UITraitCollection_resolved_system_colors_contrast_and_level(_ r: Recorder) {
    let colors: [(String, UIColor)] = [
        ("systemBlue", .systemBlue),
        ("systemBrown", .systemBrown),
        ("systemCyan", .systemCyan),
        ("systemGreen", .systemGreen),
        ("systemIndigo", .systemIndigo),
        ("systemMint", .systemMint),
        ("systemOrange", .systemOrange),
        ("systemPink", .systemPink),
        ("systemPurple", .systemPurple),
        ("systemRed", .systemRed),
        ("systemTeal", .systemTeal),
        ("systemYellow", .systemYellow),
        ("systemGray", .systemGray),
        ("systemGray2", .systemGray2),
        ("systemGray3", .systemGray3),
        ("systemGray4", .systemGray4),
        ("systemGray5", .systemGray5),
        ("systemGray6", .systemGray6),
        ("label", .label),
        ("secondaryLabel", .secondaryLabel),
        ("tertiaryLabel", .tertiaryLabel),
        ("quaternaryLabel", .quaternaryLabel),
        ("systemFill", .systemFill),
        ("secondarySystemFill", .secondarySystemFill),
        ("tertiarySystemFill", .tertiarySystemFill),
        ("quaternarySystemFill", .quaternarySystemFill),
        ("placeholderText", .placeholderText),
        ("tintColor", .tintColor),
        ("systemBackground", .systemBackground),
        ("secondarySystemBackground", .secondarySystemBackground),
        ("tertiarySystemBackground", .tertiarySystemBackground),
        ("systemGroupedBackground", .systemGroupedBackground),
        ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
        ("tertiarySystemGroupedBackground", .tertiarySystemGroupedBackground),
        ("separator", .separator),
        ("opaqueSeparator", .opaqueSeparator),
        ("link", .link),
        ("darkText", .darkText),
        ("lightText", .lightText),
        ("groupTableViewBackground", .groupTableViewBackground)
    ]
    let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]
    let contrasts: [(String, UIAccessibilityContrast)] = [("Normal", .normal), ("High", .high)]
    let levels: [(String, UIUserInterfaceLevel)] = [("Base", .base), ("Elevated", .elevated)]
    for (styleName, style) in styles {
        for (contrastName, contrast) in contrasts {
            for (levelName, level) in levels {
                let traits = UITraitCollection { traits in
                    traits.userInterfaceStyle = style
                    traits.accessibilityContrast = contrast
                    traits.userInterfaceLevel = level
                }
                for (colorName, color) in colors {
                    let key = styleName + contrastName + levelName + "." + colorName
                    r.record(key, rgba(color.resolvedColor(with: traits)), as: .color)
                }
            }
        }
    }
}
