// SPDX-License-Identifier: Apache-2.0
// Compile probe of Comparator, in another form than the public probe compile_Comparator.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_Comparator_other(_ r: Recorder) {
    let f: (Comparator) -> [Any] = { NSArray().sortedArray(comparator: $0) }
    _ = f
    r.record("compiled", true)
}
