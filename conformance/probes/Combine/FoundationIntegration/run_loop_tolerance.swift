// SPDX-License-Identifier: Apache-2.0
// Spec memo R12.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_tolerance(_ r: Recorder) {
    r.record("minimum", RunLoop.main.minimumTolerance.timeInterval)
}
