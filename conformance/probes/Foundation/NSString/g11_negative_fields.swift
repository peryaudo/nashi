// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g11_negative_fields(_ r: Recorder) {
    let x = NSRange(location: -1, length: -2)
    r.record("fields", [x.location, x.length])
    r.record("make", [NSMakeRange(-1, 0).location, NSMakeRange(-1, 0).length])
}
