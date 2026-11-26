// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) takes the output.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Just_init(_ r: Recorder) {
    let make: (String) -> Just<String> = Just<String>.init(_:)
    _ = make
    r.record("compiles", true)
}
