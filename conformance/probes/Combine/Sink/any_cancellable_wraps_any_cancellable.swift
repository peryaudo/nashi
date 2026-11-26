// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a cancellable made of another AnyCancellable is that one or a wrapper, and how often the closure runs when both are cancelled.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_wraps_any_cancellable(_ r: Recorder) {
    var count = 0
    let inner = AnyCancellable { count += 1 }
    let outer = AnyCancellable(inner)
    r.record("equal", outer == inner)
    r.record("identical", outer === inner)
    outer.cancel()
    r.record("after outer", count)
    inner.cancel()
    r.record("after inner", count)
}
