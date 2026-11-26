// SPDX-License-Identifier: Apache-2.0
// A cancellable that is let go without cancel() runs its closure then.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_deinit_runs_closure(_ r: Recorder) {
    var count = 0
    var cancellable: AnyCancellable? = AnyCancellable { count += 1 }
    withExtendedLifetime(cancellable) { r.record("while held", count) }
    cancellable = nil
    r.record("after release", count)
}
