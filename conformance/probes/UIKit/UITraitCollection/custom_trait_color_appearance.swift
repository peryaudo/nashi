// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

private struct Tint: UITraitDefinition {
    static let defaultValue = 0
    static let affectsColorAppearance = true
}
private struct Quiet: UITraitDefinition { static let defaultValue = 0 }

@MainActor
func probe_UIKit_UITraitCollection_custom_trait_color_appearance(_ r: Recorder) {
    let affecting = UITraitCollection(Tint.self, value: 1)
    let quiet = UITraitCollection(Quiet.self, value: 1)
    r.record("affecting", affecting.hasDifferentColorAppearance(comparedTo: UITraitCollection(Tint.self, value: 2)))
    r.record("affectingFromEmpty", affecting.hasDifferentColorAppearance(comparedTo: UITraitCollection()))
    r.record("quiet", quiet.hasDifferentColorAppearance(comparedTo: UITraitCollection(Quiet.self, value: 2)))
    let color = UIColor(dynamicProvider: { traits in
        traits[Tint.self] == 1 ? UIColor(red: 1, green: 1, blue: 0, alpha: 1) : UIColor(red: 0, green: 1, blue: 1, alpha: 1)
    })
    r.record("resolvedSet", rgba(color.resolvedColor(with: affecting)), as: .color)
    r.record("resolvedEmpty", rgba(color.resolvedColor(with: UITraitCollection())), as: .color)
}
