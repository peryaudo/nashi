// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func rgba(_ color: UIColor) -> [Double] {
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [Double(red), Double(green), Double(blue), Double(alpha)]
}

private final class Seen: @unchecked Sendable {
    var traits: [UITraitCollection] = []
}

@MainActor
func probe_UIKit_UITraitCollection_resolved_color_without_style(_ r: Recorder) {
    let seen = Seen()
    let color = UIColor(dynamicProvider: { traits in
        seen.traits.append(traits)
        return traits.userInterfaceStyle == .dark ? UIColor(red: 0, green: 0, blue: 1, alpha: 1) : UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    })
    let argument = UITraitCollection(preferredContentSizeCategory: .small)
    var result: [Double] = []
    UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
        seen.traits.removeAll()
        result = rgba(color.resolvedColor(with: argument))
    }
    r.record("color", result, as: .color)
    r.record("calls", seen.traits.count)
    if let first = seen.traits.first {
        r.record("receivedStyle", first.userInterfaceStyle.rawValue)
        r.record("receivedCategory", first.preferredContentSizeCategory.rawValue)
        r.record("receivedSameObject", first === argument)
        r.record("receivedIdiom", first.userInterfaceIdiom.rawValue)
    }
}
