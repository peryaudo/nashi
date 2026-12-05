// SPDX-License-Identifier: Apache-2.0
// Q3: [1] against [1.0] and against [true], all bridged from Swift.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_q3_number_kinds(_ r: Recorder) {
    let a = [1] as NSArray
    r.record("double", a.isEqual(to: [1.0]))
    r.record("bool", a.isEqual(to: [true]))
}
