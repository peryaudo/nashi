// SPDX-License-Identifier: Apache-2.0
// M8: remove(_:) on an empty array.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_m8_remove_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.remove("a")
    r.record("count", m.count)
}
