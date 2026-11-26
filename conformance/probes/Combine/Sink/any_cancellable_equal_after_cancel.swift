// SPDX-License-Identifier: Apache-2.0
// Equality of cancellables does not change with cancel().
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_equal_after_cancel(_ r: Recorder) {
    let first = AnyCancellable {}
    let second = AnyCancellable {}
    first.cancel()
    second.cancel()
    r.record("same instance", first == first)
    r.record("two instances", first == second)
}
