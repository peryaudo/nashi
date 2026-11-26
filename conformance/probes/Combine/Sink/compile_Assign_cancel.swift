// SPDX-License-Identifier: Apache-2.0
// Compile probe: cancel() takes nothing.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_cancel(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let cancel: (Assign) -> () -> Void = Assign.cancel
    _ = cancel
    r.record("compiles", true)
}
