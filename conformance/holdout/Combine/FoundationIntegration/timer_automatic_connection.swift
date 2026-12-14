// SPDX-License-Identifier: Apache-2.0
// Spec memo T4.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_automatic_connection(_ r: Recorder) {
    var count = 0
    let subscription = Timer.publish(every: 0.04, on: .main, in: .default).autoconnect().sink { _ in count += 1 }
    r.record("three values", ProbeRunLoop.run(until: { count >= 3 }, timeout: 0.3))
    subscription.cancel()
}
