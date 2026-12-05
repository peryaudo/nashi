// SPDX-License-Identifier: Apache-2.0
// S11: sortedArray(using: #selector(NSNumber.compare(_:))) on 2.5, -1, 10, 0.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_s11_selector_number_other(_ r: Recorder) {
    let a = NSArray(array: [2.5, -1.0, 10.0, 0.0])
    r.record("sorted", a.sortedArray(using: #selector(NSNumber.compare(_:))).map { ($0 as? NSNumber)?.doubleValue })
}
