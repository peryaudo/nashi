// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_curve_comparison_pairs(_ r: Recorder) {
    let pairs: [(Animation, Animation)] = [
        (.default, .default), (.linear, .linear),
        (.linear, .linear(duration: 0.35)), (.linear, .linear(duration: 2)),
        (.linear, .default), (.linear, .linear.delay(0)), (.linear, .linear.delay(0.5)),
        (.linear.delay(0.25), .linear.delay(0.25)),
        (.linear.delay(0.25).delay(0.25), .linear.delay(0.5))
    ]
    r.record("equal", pairs.map { $0.0 == $0.1 })
    r.record("equalHash", pairs.map { $0.0 == $0.1 ? $0.0.hashValue == $0.1.hashValue : true })
}
