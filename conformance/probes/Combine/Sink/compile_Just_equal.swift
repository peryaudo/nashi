// SPDX-License-Identifier: Apache-2.0
// Compile probe: == compares two Just publishers of an equatable output.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Just_equal(_ r: Recorder) {
    let equal: (Just<Int>, Just<Int>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
