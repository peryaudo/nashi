// SPDX-License-Identifier: Apache-2.0
// C12: NSSet(array:) of the integers 0 to 9999 as NSNumbers: count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSSet_c12_ten_thousand_numbers(_ r: Recorder) {
    let s = NSSet(array: (0..<10000).map { num($0) })
    r.record("count", s.count)
}
