// SPDX-License-Identifier: Apache-2.0
// M7: removeLastObject() on an empty NSMutableArray: the count afterwards. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_m7_removeLast_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.removeLastObject()
    r.record("count", m.count)
}
