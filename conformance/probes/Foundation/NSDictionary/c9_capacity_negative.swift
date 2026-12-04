// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableDictionary(capacity: -1): the count. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_c9_capacity_negative(_ r: Recorder) {
    let m = NSMutableDictionary(capacity: -1)
    r.record("count", m.count)
}
