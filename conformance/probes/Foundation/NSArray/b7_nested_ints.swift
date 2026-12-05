// SPDX-License-Identifier: Apache-2.0
// B7: [[1, 2], [3]] as NSArray: each element is NSArray, and back as? [[Int]].
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b7_nested_ints(_ r: Recorder) {
    let a = [[1, 2], [3]] as NSArray
    r.record("is_array", (0..<a.count).map { a.object(at: $0) is NSArray })
    r.record("back", a as? [[Int]])
}
