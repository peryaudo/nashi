// SPDX-License-Identifier: Apache-2.0
// E13: an array of 777 numbers through for-in: the count of elements seen and their sum.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e13_for_in_1000_other(_ r: Recorder) {
    let a = NSArray(array: Array(1...777))
    var seen = 0
    var sum = 0
    for x in a {
        seen += 1
        sum += (x as! NSNumber).intValue
    }
    r.record("seen", seen)
    r.record("sum", sum)
}
