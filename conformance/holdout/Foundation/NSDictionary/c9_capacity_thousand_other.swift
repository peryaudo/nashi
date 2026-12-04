// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableDictionary(capacity: 10): the count, then the count after 50 entries are added.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_c9_capacity_thousand_other(_ r: Recorder) {
    let m = NSMutableDictionary(capacity: 10)
    r.record("count", m.count)
    for i in 0..<50 { m.setObject(num(i), forKey: num(i)) }
    r.record("count_after", m.count)
}
