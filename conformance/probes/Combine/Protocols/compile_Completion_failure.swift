// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case failure carries a Failure.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Completion_failure(_ r: Recorder) {
    struct Plain: Error {}
    let make: (Plain) -> Subscribers.Completion<Plain> = Subscribers.Completion<Plain>.failure
    _ = make
    r.record("compiles", true)
}
