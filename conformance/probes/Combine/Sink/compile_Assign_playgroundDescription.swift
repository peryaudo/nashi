// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property playgroundDescription is of any type.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_playgroundDescription(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let read: (Assign) -> Any = { $0.playgroundDescription }
    _ = read
    r.record("compiles", true)
}
