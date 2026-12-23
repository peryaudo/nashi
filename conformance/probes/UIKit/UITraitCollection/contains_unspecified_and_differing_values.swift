// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_contains_unspecified_and_differing_values(_ r: Recorder) {
    let c = UITraitCollection(userInterfaceStyle: .dark)
    r.record("unspecifiedStyle", c.containsTraits(in: UITraitCollection(userInterfaceStyle: .unspecified)))
    r.record("unspecifiedOtherTrait", c.containsTraits(in: UITraitCollection(horizontalSizeClass: .unspecified)))
    r.record("otherValue", c.containsTraits(in: UITraitCollection(userInterfaceStyle: .light)))
    r.record("absentTrait", c.containsTraits(in: UITraitCollection(displayScale: 2)))
    r.record("zeroScale", c.containsTraits(in: UITraitCollection(displayScale: 0)))
}
