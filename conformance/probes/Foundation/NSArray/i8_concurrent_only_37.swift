// SPDX-License-Identifier: Apache-2.0
// I8: indexOfObject(options: .concurrent, passingTest:) on 1 to 50 with a test only 37 passes.
import Foundation
import ProbeKit

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i8_concurrent_only_37(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    let i = a.indexOfObject(options: .concurrent, passingTest: { x, _, _ in (x as! NSNumber).intValue == 37 })
    r.record("index", found(i))
}
