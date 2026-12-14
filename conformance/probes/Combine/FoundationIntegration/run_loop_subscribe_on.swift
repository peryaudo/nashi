// SPDX-License-Identifier: Apache-2.0
// Spec memo R19.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_subscribe_on(_ r: Recorder) {
    var subscribed = false
    let link = Just(1).handleEvents(receiveSubscription: { _ in subscribed = true })
        .subscribe(on: RunLoop.main).sink { _ in }
    r.record("inline", subscribed)
    r.record("after turn", ProbeRunLoop.run(until: { subscribed }, timeout: 0.2))
    link.cancel()
}
