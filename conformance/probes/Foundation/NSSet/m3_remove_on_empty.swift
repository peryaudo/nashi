// SPDX-License-Identifier: Apache-2.0
// M3: remove(_:) on an empty set, alone in its probe: count, or the call ends the process.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_m3_remove_on_empty(_ r: Recorder) {
    let m = NSMutableSet()
    r.record("before", true)
    m.remove(str("z"))
    r.record("count", m.count)
}
