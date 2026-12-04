// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.count, in another form than the public probe compile_NSDictionary_count.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_count_other(_ r: Recorder) {
    let d = NSDictionary()
    let n: Int = d.count
    _ = n
    r.record("compiled", true)
}
