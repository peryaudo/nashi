// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_color_difference_nil_and_styles(_ r: Recorder) {
    let light = UITraitCollection(userInterfaceStyle: .light)
    let dark = UITraitCollection(userInterfaceStyle: .dark)
    r.record("nil", light.hasDifferentColorAppearance(comparedTo: nil))
    r.record("darkNil", dark.hasDifferentColorAppearance(comparedTo: nil))
    r.record("emptyNil", UITraitCollection().hasDifferentColorAppearance(comparedTo: nil))
    r.record("lightDark", light.hasDifferentColorAppearance(comparedTo: dark))
    r.record("darkLight", dark.hasDifferentColorAppearance(comparedTo: light))
    r.record("lightLight", light.hasDifferentColorAppearance(comparedTo: UITraitCollection(userInterfaceStyle: .light)))
    r.record("self", dark.hasDifferentColorAppearance(comparedTo: dark))
}
