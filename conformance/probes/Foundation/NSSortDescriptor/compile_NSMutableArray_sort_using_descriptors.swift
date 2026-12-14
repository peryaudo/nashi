// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_compile_NSMutableArray_sort_using_descriptors(_ r: Recorder) {
    let declaration: (NSMutableArray, [NSSortDescriptor]) -> Void = { $0.sort(using: $1) }
    _ = declaration
    r.record("compiled", true)
}
