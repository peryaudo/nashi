// SPDX-License-Identifier: Apache-2.0
// B7: [[4], [], [5, 6, 7]] as NSArray: each element is NSArray, and back as? [[Int]].
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b7_nested_ints_other(_ r: Recorder) {
    let a = [[4], [], [5, 6, 7]] as NSArray
    r.record("is_array", (0..<a.count).map { a.object(at: $0) is NSArray })
    r.record("back", a as? [[Int]])
}
