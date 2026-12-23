// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_contains_subset_direction(_ r: Recorder) {
    let style = UITraitCollection(userInterfaceStyle: .dark)
    let both = UITraitCollection(traitsFrom: [style, UITraitCollection(horizontalSizeClass: .compact)])
    r.record("bothContainsStyle", both.containsTraits(in: style))
    r.record("styleContainsBoth", style.containsTraits(in: both))
    r.record("self", both.containsTraits(in: both))
}
