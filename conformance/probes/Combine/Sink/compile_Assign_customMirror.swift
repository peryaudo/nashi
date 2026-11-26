// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property customMirror is a mirror.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_customMirror(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let read: (Assign) -> Mirror = { $0.customMirror }
    _ = read
    r.record("compiles", true)
}
