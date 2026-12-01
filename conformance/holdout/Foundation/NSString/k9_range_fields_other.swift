// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k9_range_fields_other(_ r: Recorder) {
    var r1 = NSRange()
    r1.location = 7
    r1.length = 1
    let r2 = NSRange(location: 7, length: 1)
    r.record("fields", [r1.location, r1.length])
    r.record("equal", r1 == r2)
}
