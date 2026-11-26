// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property keyPath is a reference-writable key path.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_keyPath(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let read: (Assign) -> ReferenceWritableKeyPath<Box, Int> = { $0.keyPath }
    _ = read
    r.record("compiles", true)
}
