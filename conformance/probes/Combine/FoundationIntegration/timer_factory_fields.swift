// SPDX-License-Identifier: Apache-2.0
// Spec memo T2.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_factory_fields(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.5, on: .main, in: .common)
    r.record("interval", publisher.interval)
    r.record("run loop", publisher.runLoop === RunLoop.main)
    r.record("common mode", publisher.mode == .common)
    r.record("options omitted", publisher.options == nil)
}
