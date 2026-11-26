// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property description is a string.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_description(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let read: (Assign) -> String = { $0.description }
    _ = read
    r.record("compiles", true)
}
