// SPDX-License-Identifier: Apache-2.0
// Spec memo T2.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_initializer_fields(_ r: Recorder) {
    let publisher = Timer.TimerPublisher(interval: 0.75, tolerance: 0.125, runLoop: .main, mode: .default, options: .init())
    r.record("interval", publisher.interval)
    r.record("tolerance", publisher.tolerance)
    r.record("run loop", publisher.runLoop === RunLoop.main)
    r.record("default mode", publisher.mode == .default)
    r.record("options supplied", publisher.options != nil)
}
