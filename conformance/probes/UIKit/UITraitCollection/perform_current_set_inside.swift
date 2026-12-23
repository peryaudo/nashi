// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_perform_current_set_inside(_ r: Recorder) {
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    UITraitCollection.current = UITraitCollection(displayScale: 1)
    var inside: [Double] = []
    UITraitCollection(displayScale: 2).performAsCurrent {
        inside.append(Double(UITraitCollection.current.displayScale))
        UITraitCollection.current = UITraitCollection(displayScale: 3)
        inside.append(Double(UITraitCollection.current.displayScale))
    }
    r.record("inside", inside)
    r.record("after", Double(UITraitCollection.current.displayScale))
}
