// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_copper_token_roundtrip(_ r: Recorder) {
    let states: [UIScene.ActivationState] = [.background, .foregroundActive, .unattached, .foregroundInactive]
    let raw = states.map { $0.rawValue }
    r.record("raw", raw)
    r.record("roundTrip", states.map { UIScene.ActivationState(rawValue: $0.rawValue) == $0 })
    r.record("outside", [raw.min()! - 2, raw.max()! + 2].map { UIScene.ActivationState(rawValue: $0)?.rawValue })
    r.record("distinct", Set(states).count)
}
