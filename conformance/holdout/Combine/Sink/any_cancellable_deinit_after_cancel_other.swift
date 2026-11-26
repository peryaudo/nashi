// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether letting go of a cancellable after cancel() runs the closure again.
// The public set observes the same behavior with other inputs in any_cancellable_deinit_after_cancel.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_deinit_after_cancel_other(_ r: Recorder) {
    var count = 0
    var cancellable: AnyCancellable? = AnyCancellable { count += 5 }
    cancellable?.cancel()
    r.record("after cancel", count)
    cancellable = nil
    r.record("after release", count)
}
