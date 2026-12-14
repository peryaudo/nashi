// SPDX-License-Identifier: Apache-2.0
// S4: whether an NSNumber responds to the selector compare(_:) that keysSortedByValue(using:) sends.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_s4_selector_numbers_responds(_ r: Recorder) {
    let n = NSNumber(value: 2)
    r.record("responds", n.responds(to: #selector(NSNumber.compare(_:))))
}
