// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(completeImmediately:) takes a Boolean that has a default.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Empty_init(_ r: Recorder) {
    let make: (Bool) -> Empty<Int, Never> = Empty<Int, Never>.init(completeImmediately:)
    let withDefault: () -> Empty<Int, Never> = { Empty<Int, Never>() }
    _ = (make, withDefault)
    r.record("compiles", true)
}
