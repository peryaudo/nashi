// SPDX-License-Identifier: Apache-2.0
// Spec memo T2.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_alternate_factory_fields(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.75, on: .main, in: .default)
    r.record("interval", publisher.interval)
    r.record("run loop", publisher.runLoop === RunLoop.main)
    r.record("default mode", publisher.mode == .default)
    r.record("options omitted", publisher.options == nil)
}
