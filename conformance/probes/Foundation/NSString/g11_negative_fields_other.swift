// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g11_negative_fields_other(_ r: Recorder) {
    let x = NSRange(location: -100, length: 5)
    r.record("fields", [x.location, x.length])
    r.record("make", [NSMakeRange(7, -7).location, NSMakeRange(7, -7).length])
}
