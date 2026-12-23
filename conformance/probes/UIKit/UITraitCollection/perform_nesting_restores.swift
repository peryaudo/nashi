// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UITraitCollection_perform_nesting_restores(_ r: Recorder) {
    let saved = UITraitCollection.current
    defer { UITraitCollection.current = saved }
    UITraitCollection.current = UITraitCollection(userInterfaceStyle: .light)
    var steps: [Int] = []
    func style() { steps.append(UITraitCollection.current.userInterfaceStyle.rawValue) }
    style()
    UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
        style()
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent { style() }
        style()
    }
    style()
    r.record("steps", steps)
}
