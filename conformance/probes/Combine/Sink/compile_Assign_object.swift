// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property object is an optional root.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_object(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let read: (Assign) -> Box? = { $0.object }
    _ = read
    r.record("compiles", true)
}
