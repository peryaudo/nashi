// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the closure runs again for a second cancel().
// The public set observes the same behavior with other inputs in any_cancellable_cancel_twice.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_cancel_three_times(_ r: Recorder) {
    var count = 0
    let cancellable = AnyCancellable { count += 1 }
    for _ in 0..<3 {
        cancellable.cancel()
    }
    r.record("count", count)
}
