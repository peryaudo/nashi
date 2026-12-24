// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_NashiHost_Orientation_mask_set_relations(_ r: Recorder) {
    let masks: [(String, UIInterfaceOrientationMask)] = [
        ("landscape", .landscape), ("landscapeLeft", .landscapeLeft), ("landscapeRight", .landscapeRight),
        ("all", .all), ("allButUpsideDown", .allButUpsideDown),
    ]
    for (first, a) in masks {
        for (second, b) in masks {
            r.record(first + "Contains_" + second, a.contains(b))
            r.record(first + "Union_" + second, Int(a.union(b).rawValue))
        }
    }
}
