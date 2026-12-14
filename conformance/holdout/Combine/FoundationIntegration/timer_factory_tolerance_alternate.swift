// SPDX-License-Identifier: Apache-2.0
// Spec memo T1.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_factory_tolerance_alternate(_ r: Recorder) {
    let value = Timer.publish(every: 0.75, tolerance: 0.125, on: .main, in: .default)
    r.record("explicit", value.tolerance)
}
