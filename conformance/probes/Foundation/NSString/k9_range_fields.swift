// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k9_range_fields(_ r: Recorder) {
    var x = NSRange()
    x.location = 3
    x.length = 2
    r.record("fields", [x.location, x.length])
    r.record("equal", x == NSRange(location: 3, length: 2))
}
