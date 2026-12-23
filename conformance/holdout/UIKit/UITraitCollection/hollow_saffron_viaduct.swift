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
func probe_UIKit_UITraitCollection_hollow_saffron_viaduct(_ r: Recorder) {
    let color = UIColor(dynamicProvider: { traits in
        traits.userInterfaceStyle == .light ? UIColor(red: 0.5, green: 0, blue: 0.5, alpha: 1) : UIColor(red: 0, green: 0.5, blue: 0.5, alpha: 1)
    })
    UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
        r.record("empty", rgba(color.resolvedColor(with: UITraitCollection())), as: .color)
        r.record("dark", rgba(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))), as: .color)
    }
    let traits = UITraitCollection { $0.userInterfaceStyle = .dark; $0.userInterfaceLevel = .elevated }
    r.record("grouped", rgba(UIColor.secondarySystemBackground.resolvedColor(with: traits)), as: .color)
    r.record("separator", rgba(UIColor.separator.resolvedColor(with: UITraitCollection(accessibilityContrast: .high))), as: .color)
}
