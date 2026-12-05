// SPDX-License-Identifier: Apache-2.0
// K6: whether removeObjects(fromIndices:numIndices:), deprecated since 4.0, builds.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k6_removeObjects_fromIndices_builds(_ r: Recorder) {
    let f: (NSMutableArray, UnsafeMutablePointer<Int>, Int) -> Void = { $0.removeObjects(fromIndices: $1, numIndices: $2) }
    _ = f
    r.record("compiled", true)
}
