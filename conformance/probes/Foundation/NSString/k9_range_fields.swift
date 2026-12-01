// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k9_range_fields(_ r: Recorder) {
    var r1 = NSRange()
    r1.location = 3
    r1.length = 2
    let r2 = NSRange(location: 3, length: 2)
    r.record("fields", [r1.location, r1.length])
    r.record("equal", r1 == r2)
}
