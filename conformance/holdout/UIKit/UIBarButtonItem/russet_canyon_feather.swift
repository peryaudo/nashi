// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_russet_canyon_feather(_ r: Recorder) {
    let one = UIBarButtonItem(barButtonSystemItem: .play, target: nil, action: nil)
    let two = UIBarButtonItem(barButtonSystemItem: .play, target: nil, action: nil)
    r.record("twins", one == two)
    let first = one.creatingMovableGroup(customizationIdentifier: "left")
    let second = two.creatingFixedGroup()
    r.record("own", [one.buttonGroup === first, two.buttonGroup === second, one.buttonGroup === two.buttonGroup])
    let third = one.creatingFixedGroup()
    r.record("moved", [one.buttonGroup === third, one.buttonGroup === first, two.buttonGroup === second])
    withExtendedLifetime((first, second, third)) {}
}
