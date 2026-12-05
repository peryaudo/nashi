// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.index(of:in:), in another form than the public probe compile_NSArray_index_of_in.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_index_of_in_other(_ r: Recorder) {
    let f: (NSArray) -> Int = { $0.index(of: NSObject(), in: NSRange(location: 0, length: 0)) }
    _ = f
    r.record("compiled", true)
}
