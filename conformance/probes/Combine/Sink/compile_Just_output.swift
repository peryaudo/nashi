// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property output has the output type.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Just_output(_ r: Recorder) {
    let read: (Just<String>) -> String = { $0.output }
    _ = read
    r.record("compiles", true)
}
