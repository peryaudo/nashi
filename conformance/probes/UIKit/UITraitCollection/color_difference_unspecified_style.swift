// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func differs(_ a: UITraitCollection, _ b: UITraitCollection) -> Bool {
    a.hasDifferentColorAppearance(comparedTo: b)
}

@MainActor
func probe_UIKit_UITraitCollection_color_difference_unspecified_style(_ r: Recorder) {
    let empty = UITraitCollection()
    r.record("emptyLight", differs(empty, UITraitCollection(userInterfaceStyle: .light)))
    r.record("emptyDark", differs(empty, UITraitCollection(userInterfaceStyle: .dark)))
    r.record("lightEmpty", differs(UITraitCollection(userInterfaceStyle: .light), empty))
    r.record("emptyUnspecified", differs(empty, UITraitCollection(userInterfaceStyle: .unspecified)))
}
