// SPDX-License-Identifier: Apache-2.0
// M6: removeAllObjects() on six entries: the count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_m6_removeAll_three_other(_ r: Recorder) {
    let m = NSMutableDictionary(objects: (0..<6).map { num($0) }, forKeys: (0..<6).map { num($0) })
    m.removeAllObjects()
    r.record("count", m.count)
}
