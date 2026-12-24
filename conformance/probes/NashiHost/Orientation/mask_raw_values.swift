// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_NashiHost_Orientation_mask_raw_values(_ r: Recorder) {
    let masks: [(String, UIInterfaceOrientationMask)] = [
        ("portrait", .portrait), ("landscapeLeft", .landscapeLeft), ("landscapeRight", .landscapeRight),
        ("portraitUpsideDown", .portraitUpsideDown), ("landscape", .landscape), ("all", .all),
        ("allButUpsideDown", .allButUpsideDown),
    ]
    for (name, mask) in masks { r.record(name + "Mask", Int(mask.rawValue)) }
    let orientations: [(String, UIInterfaceOrientation)] = [
        ("unknown", .unknown), ("portrait", .portrait), ("portraitUpsideDown", .portraitUpsideDown),
        ("landscapeLeft", .landscapeLeft), ("landscapeRight", .landscapeRight),
    ]
    for (name, orientation) in orientations {
        r.record(name + "Orientation", orientation.rawValue)
        let bit = UIInterfaceOrientationMask(rawValue: 1 << UInt(orientation.rawValue))
        r.record(name + "Bit", masks.filter { $0.1 == bit }.map { $0.0 })
    }
}
