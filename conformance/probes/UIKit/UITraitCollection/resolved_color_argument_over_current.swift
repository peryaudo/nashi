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
func probe_UIKit_UITraitCollection_resolved_color_argument_over_current(_ r: Recorder) {
    let color = UIColor(dynamicProvider: { traits in
        traits.userInterfaceStyle == .dark ? UIColor(red: 0, green: 1, blue: 0, alpha: 1) : UIColor(red: 1, green: 0, blue: 1, alpha: 1)
    })
    UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
        r.record("light", rgba(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))), as: .color)
    }
    UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
        r.record("dark", rgba(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))), as: .color)
    }
}
