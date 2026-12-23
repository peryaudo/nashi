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
func probe_UIKit_UITraitCollection_dynamic_color_components_follow_current(_ r: Recorder) {
    let color = UIColor(dynamicProvider: { traits in
        traits.userInterfaceStyle == .dark ? UIColor(red: 0.25, green: 0.5, blue: 0.75, alpha: 1) : UIColor(red: 0.75, green: 0.5, blue: 0.25, alpha: 1)
    })
    for (name, style) in [("dark", UIUserInterfaceStyle.dark), ("light", .light)] {
        UITraitCollection(userInterfaceStyle: style).performAsCurrent {
            r.record(name + ".components", rgba(color), as: .color)
            r.record(name + ".cgColor", (color.cgColor.components ?? []).map { Double($0) }, as: .color)
        }
    }
}
