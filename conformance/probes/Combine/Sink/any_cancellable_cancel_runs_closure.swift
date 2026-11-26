// SPDX-License-Identifier: Apache-2.0
// cancel() runs the closure the cancellable was made with, which did not run before.
import Combine
import ProbeKit

func probe_Combine_Sink_any_cancellable_cancel_runs_closure(_ r: Recorder) {
    var events: [String] = []
    let cancellable = AnyCancellable { events.append("closure") }
    events.append("made")
    cancellable.cancel()
    events.append("cancelled")
    r.record("events", events)
}
