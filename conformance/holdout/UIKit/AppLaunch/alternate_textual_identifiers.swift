// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_alternate_textual_identifiers(_ r: Recorder) {
    let inputs = ["different", "", "different case"]
    let keys = inputs.map { UIApplication.LaunchOptionsKey(rawValue: $0) }
    r.record("raw", keys.map { $0.rawValue })
    r.record("equal", keys[0] == UIApplication.LaunchOptionsKey(rawValue: inputs[0]))
    r.record("unequal", keys[0] != keys[2])
    r.record("hashEqual", keys[0].hashValue == UIApplication.LaunchOptionsKey(rawValue: inputs[0]).hashValue)
    r.record("lookup", [keys[0]: 18, keys[1]: 24][UIApplication.LaunchOptionsKey(rawValue: "")])
}
