// SPDX-License-Identifier: Apache-2.0
// Spec memo R11.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_now(_ r: Recorder) {
    let before = Date()
    let value = RunLoop.main.now.date
    let after = Date()
    r.record("inside bracket", before <= value && value <= after)
}
