// SPDX-License-Identifier: Apache-2.0
// Compile probe: == compares two Fail publishers of an equatable failure, whatever the output.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Fail_equal(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    struct Plain {}
    let equal: (Fail<Plain, Failed>, Fail<Plain, Failed>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
