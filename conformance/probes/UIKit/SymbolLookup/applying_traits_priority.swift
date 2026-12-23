// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_applying_traits_priority(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    let dark = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .dark))
    let light = UIImage.Configuration(traitCollection: UITraitCollection(userInterfaceStyle: .light))
    let large = UIImage.Configuration(traitCollection: UITraitCollection(preferredContentSizeCategory: .large))
    let small = UIImage.Configuration(traitCollection: UITraitCollection(preferredContentSizeCategory: .extraSmall))
    let scaled = UIImage.Configuration(traitCollection: UITraitCollection(displayScale: 2))
    r.record("lightOverDark", dark.applying(light).traitCollection?.userInterfaceStyle.rawValue ?? -9)
    r.record("unsetOverDark", dark.applying(scaled).traitCollection?.userInterfaceStyle.rawValue ?? -9)
    r.record("unsetScale", num(dark.applying(scaled).traitCollection?.displayScale ?? -9))
    r.record("bothUnset", scaled.applying(scaled).traitCollection?.userInterfaceStyle.rawValue ?? -9)
    r.record("categoryOverDark", dark.applying(large).traitCollection?.userInterfaceStyle.rawValue ?? -9)
    r.record("addedCategory", dark.applying(large).traitCollection?.preferredContentSizeCategory.rawValue ?? "nil")
    r.record("largeOverSmall", small.applying(large).traitCollection?.preferredContentSizeCategory.rawValue ?? "nil")
    r.record("unsetOverSmall", small.applying(dark).traitCollection?.preferredContentSizeCategory.rawValue ?? "nil")
    r.record("categoriesBothUnsetStyle", large.applying(large).traitCollection?.userInterfaceStyle.rawValue ?? -9)
}
