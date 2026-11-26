// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property completeImmediately is a Boolean.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Empty_completeImmediately(_ r: Recorder) {
    let read: (Empty<Int, Never>) -> Bool = { $0.completeImmediately }
    _ = read
    r.record("compiles", true)
}
