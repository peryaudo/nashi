// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Zip.==(_:_:) has the documented type where the publishers are Equatable.
import Combine
import ProbeKit

func probe_Combine_Combining_compile_Zip_equal(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let equal: (Publishers.Zip<Just<Int>, Just<String>>, Publishers.Zip<Just<Int>, Just<String>>) -> Bool = (==)
    _ = equal
    r.record("compiles", true)
}
