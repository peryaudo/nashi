// SPDX-License-Identifier: Apache-2.0
// Compile probe: count can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_count(_ r: Recorder) {
    let k: WritableKeyPath<Data, Int> = \Data.count
    _ = k
    r.record("compiles", true)
}
