// SPDX-License-Identifier: Apache-2.0
// Two cancellables are equal only when they are the same instance.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_equal(_ r: Recorder) {
    let closure: () -> Void = {}
    let first = AnyCancellable(closure)
    let second = AnyCancellable(closure)
    let alias = first
    r.record("same instance", first == alias)
    r.record("two instances", first == second)
    r.record("not equal", first != second)
}
