// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property receiveValue is a closure of the input.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Sink_receiveValue(_ r: Recorder) {
    let read: (Subscribers.Sink<Int, Never>) -> (Int) -> Void = { $0.receiveValue }
    _ = read
    r.record("compiles", true)
}
