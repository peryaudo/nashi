// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.count, in another form than the public probe compile_NSArray_count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_count_other(_ r: Recorder) {
    let x: Int = NSArray().count
    _ = x
    r.record("compiled", true)
}
