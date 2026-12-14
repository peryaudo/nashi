// SPDX-License-Identifier: Apache-2.0
// Spec memo R18.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_receive_on_alternate(_ r: Recorder) {
    var log: [String] = []
    let link = Just(17).receive(on: RunLoop.main).sink(
        receiveCompletion: { _ in log.append("finished") },
        receiveValue: { value in log.append(String(value)) }
    )
    r.record("inline", log)
    _ = ProbeRunLoop.run(until: { log.count == 2 }, timeout: 0.25)
    r.record("after turn", log)
    withExtendedLifetime(link) {}
}
