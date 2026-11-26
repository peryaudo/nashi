// SPDX-License-Identifier: Apache-2.0
// A cancellable that is let go without cancel() runs its closure then.
// The public set observes the same behavior with other inputs in any_cancellable_deinit_runs_closure.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_deinit_runs_closure_other(_ r: Recorder) {
    var count = 10
    var cancellable: AnyCancellable? = AnyCancellable { count += 1 }
    withExtendedLifetime(cancellable) { r.record("while held", count) }
    cancellable = nil
    r.record("after release", count)
}
