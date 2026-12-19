// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_state_raw_values(_ r: Recorder) {
    let states: [UIApplication.State] = [.active, .inactive, .background]
    r.record("values", states.map { $0.rawValue })
    r.record("invalid", [-1, 3].map { UIApplication.State(rawValue: $0)?.rawValue })
    r.record("roundTrip", states.map { UIApplication.State(rawValue: $0.rawValue) == $0 })
}
