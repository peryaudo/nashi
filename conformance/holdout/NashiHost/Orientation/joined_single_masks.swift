// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_NashiHost_Orientation_joined_single_masks(_ r: Recorder) {
    let sides = UIInterfaceOrientationMask.landscapeLeft.union(.landscapeRight)
    r.record("sidesEqualsLandscape", sides == .landscape)
    let upright = UIInterfaceOrientationMask.portrait.union(.landscapeLeft)
    r.record("uprightAndLeft", Int(upright.rawValue))
    r.record("uprightAndLeftHasRight", upright.contains(.landscapeRight))
    r.record("allButUpsideDownHasUprightAndLeft", UIInterfaceOrientationMask.allButUpsideDown.contains(upright))
    r.record("landscapeSharedWithUpright", Int(UIInterfaceOrientationMask.landscape.intersection(upright).rawValue))
}
