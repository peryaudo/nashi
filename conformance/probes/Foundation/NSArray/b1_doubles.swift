// SPDX-License-Identifier: Apache-2.0
// B1: [1.5, 2.5] as NSArray: the doubleValues.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b1_doubles(_ r: Recorder) {
    let a = [1.5, 2.5] as NSArray
    r.record("values", (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.doubleValue })
}
