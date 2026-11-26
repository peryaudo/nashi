// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether letting go of a cancellable after cancel() runs the closure again.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_deinit_after_cancel(_ r: Recorder) {
    var count = 0
    var cancellable: AnyCancellable? = AnyCancellable { count += 1 }
    cancellable?.cancel()
    r.record("after cancel", count)
    cancellable = nil
    r.record("after release", count)
}
