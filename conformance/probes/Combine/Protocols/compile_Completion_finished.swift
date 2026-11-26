// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case finished has no payload.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Completion_finished(_ r: Recorder) {
    let value: Subscribers.Completion<Never> = .finished
    _ = value
    r.record("compiles", true)
}
