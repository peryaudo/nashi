// SPDX-License-Identifier: Apache-2.0
// A completion whose failure type is Never has only the finished state.
import Combine
import ProbeKit

func probe_Combine_Protocols_completion_never_failure(_ r: Recorder) {
    let a: Subscribers.Completion<Never> = .finished
    let b: Subscribers.Completion<Never> = .finished
    r.record("equal", a == b)
    r.record("setCount", Set([a, b]).count)
}
