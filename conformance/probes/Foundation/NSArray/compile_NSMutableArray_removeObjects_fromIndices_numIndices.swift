// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObjects(fromIndices:numIndices:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObjects_fromIndices_numIndices(_ r: Recorder) {
    let f: (NSMutableArray, UnsafeMutablePointer<Int>, Int) -> Void = { $0.removeObjects(fromIndices: $1, numIndices: $2) }
    _ = f
    r.record("compiled", true)
}
