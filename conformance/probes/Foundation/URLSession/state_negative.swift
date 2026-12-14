// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_state_negative(_ r: Recorder) {
    r.record("result", URLSessionTask.State(rawValue: -1)?.rawValue)
}
