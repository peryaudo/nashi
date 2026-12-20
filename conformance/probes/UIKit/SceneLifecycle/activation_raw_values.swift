// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_activation_raw_values(_ r: Recorder) {
    let states: [UIScene.ActivationState] = [.unattached, .foregroundInactive, .foregroundActive, .background]
    let raw = states.map { $0.rawValue }
    r.record("raw", raw)
    r.record("roundTrip", states.map { UIScene.ActivationState(rawValue: $0.rawValue) == $0 })
    r.record("outside", [raw.min()! - 1, raw.max()! + 1].map { UIScene.ActivationState(rawValue: $0)?.rawValue })
    r.record("distinct", Set(states).count)
}
