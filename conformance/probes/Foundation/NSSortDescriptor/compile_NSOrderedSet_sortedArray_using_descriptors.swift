// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSOrderedSet_sortedArray_using_descriptors(_ r: Recorder) {
    let declaration: (NSOrderedSet, [NSSortDescriptor]) -> [Any] = { $0.sortedArray(using: $1) }
    _ = declaration
    r.record("compiled", true)
}
