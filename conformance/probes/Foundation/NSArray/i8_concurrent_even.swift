// SPDX-License-Identifier: Apache-2.0
// I8: indexOfObject(options: .concurrent, passingTest:) on 1 to 50 with the test even: whether the result is the index of an even number.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_i8_concurrent_even(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    let i = a.indexOfObject(options: .concurrent, passingTest: { x, _, _ in (x as! NSNumber).intValue % 2 == 0 })
    r.record("even", i != NSNotFound && i < 50 && (i + 1) % 2 == 0)
}
