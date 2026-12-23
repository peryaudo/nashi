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
    let colors: [(String, UIColor)] = [("background", .systemBackground), ("label", .label), ("secondary", .secondaryLabel), ("blue", .systemBlue)]
    let variants: [(String, UIUserInterfaceStyle, UIAccessibilityContrast, UIUserInterfaceLevel)] = [
        ("lightNormalBase", .light, .normal, .base),
        ("lightHighBase", .light, .high, .base),
        ("darkNormalBase", .dark, .normal, .base),
        ("darkNormalElevated", .dark, .normal, .elevated),
        ("darkHighElevated", .dark, .high, .elevated)
    ]
    for (name, style, contrast, level) in variants {
        let traits = UITraitCollection { traits in
            traits.userInterfaceStyle = style
            traits.accessibilityContrast = contrast
            traits.userInterfaceLevel = level
        }
        for (colorName, color) in colors {
            r.record(name + "." + colorName, rgba(color.resolvedColor(with: traits)), as: .color)
        }
    }
}
