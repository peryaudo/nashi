// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from an empty Swift set: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c6_set_swift_empty(_ r: Recorder) {
    let v: Set<AnyHashable> = []
    let s = NSSet(set: v)
    r.record("count", s.count)
}
