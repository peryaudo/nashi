// SPDX-License-Identifier: Apache-2.0
// I5: indexOfObject(passingTest:) on an empty array: whether NSNotFound, and the calls.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_i5_passing_empty(_ r: Recorder) {
    var calls = 0
    let i = NSArray().indexOfObject(passingTest: { _, _, _ in
        calls += 1
        return true
    })
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
