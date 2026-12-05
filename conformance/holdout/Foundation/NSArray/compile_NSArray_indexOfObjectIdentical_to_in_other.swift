// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexOfObjectIdentical(to:in:), in another form than the public probe compile_NSArray_indexOfObjectIdentical_to_in.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexOfObjectIdentical_to_in_other(_ r: Recorder) {
    let f: (NSArray) -> Int = { $0.indexOfObjectIdentical(to: NSObject(), in: NSRange(location: 0, length: 0)) }
    _ = f
    r.record("compiled", true)
}
