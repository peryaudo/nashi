// SPDX-License-Identifier: Apache-2.0
// Spec memo T1.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_factory_tolerance(_ r: Recorder) {
    let explicit = Timer.publish(every: 0.5, tolerance: 0.25, on: .main, in: .common)
    let omitted = Timer.publish(every: 0.5, on: .main, in: .common)
    r.record("explicit", explicit.tolerance)
    r.record("omitted", omitted.tolerance)
}
