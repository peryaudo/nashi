// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_state_past_last(_ r: Recorder) {
    r.record("result", URLSessionTask.State(rawValue: 4)?.rawValue)
}
