// SPDX-License-Identifier: Apache-2.0
// Compile probe of Comparator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_Comparator(_ r: Recorder) {
    let f: Comparator = { _, _ in .orderedSame }
    _ = f
    r.record("compiled", true)
}
