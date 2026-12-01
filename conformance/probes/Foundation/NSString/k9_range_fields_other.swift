// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k9_range_fields_other(_ r: Recorder) {
    var x = NSRange(location: 1, length: 1)
    x.location = 10
    x.length = 0
    r.record("fields", [x.location, x.length])
    r.record("equal", x == NSRange(location: 10, length: 0))
}
