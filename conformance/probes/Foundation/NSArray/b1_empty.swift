// SPDX-License-Identifier: Apache-2.0
// B1: [] as [Int] as NSArray: count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b1_empty(_ r: Recorder) {
    let a = [] as [Int] as NSArray
    r.record("count", a.count)
}
