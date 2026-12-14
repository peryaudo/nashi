// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_state_raw_values(_ r: Recorder) {
    typealias Value = URLSessionTask.State
    r.record("canceling", Value.canceling.rawValue)
    r.record("completed", Value.completed.rawValue)
    r.record("running", Value.running.rawValue)
    r.record("suspended", Value.suspended.rawValue)
}
