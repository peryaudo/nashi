// SPDX-License-Identifier: Apache-2.0
// V3: setValue(_:forKey:) on an empty array: the count afterwards.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_v3_setValue_empty(_ r: Recorder) {
    let a = NSMutableArray()
    a.setValue(5, forKey: "k")
    r.record("count", a.count)
}
