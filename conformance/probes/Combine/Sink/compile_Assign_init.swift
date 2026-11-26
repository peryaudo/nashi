// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(object:keyPath:) takes the root and a reference-writable key path.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Assign_init(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    let make: (Box, ReferenceWritableKeyPath<Box, Int>) -> Assign = Assign.init(object:keyPath:)
    _ = make
    r.record("compiles", true)
}
