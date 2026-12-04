// SPDX-License-Identifier: Apache-2.0
// M6: removeAllObjects() on an empty dictionary: the count.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_m6_removeAll_empty(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.removeAllObjects()
    r.record("count", m.count)
}
