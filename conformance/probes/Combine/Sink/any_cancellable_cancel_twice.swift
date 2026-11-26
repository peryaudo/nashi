// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the closure runs again for a second cancel().
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_cancel_twice(_ r: Recorder) {
    var count = 0
    let cancellable = AnyCancellable { count += 1 }
    for _ in 0..<2 {
        cancellable.cancel()
    }
    r.record("count", count)
}
