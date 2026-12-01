// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g11_negative_fields_h(_ r: Recorder) {
    let x = NSRange(location: -5, length: -7)
    r.record("fields", [x.location, x.length])
}
