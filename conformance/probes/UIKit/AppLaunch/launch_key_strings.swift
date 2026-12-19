// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_launch_key_strings(_ r: Recorder) {
    let inputs = ["ordinary", "", "Mixed Case"]
    let keys = inputs.map { UIApplication.LaunchOptionsKey(rawValue: $0) }
    r.record("raw", keys.map { $0.rawValue })
    r.record("equal", keys[0] == UIApplication.LaunchOptionsKey(rawValue: inputs[0]))
    r.record("unequal", keys[0] != keys[2])
    r.record("hashEqual", keys[0].hashValue == UIApplication.LaunchOptionsKey(rawValue: inputs[0]).hashValue)
    r.record("lookup", [keys[0]: 12, keys[1]: 34][UIApplication.LaunchOptionsKey(rawValue: "")])
}
