// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g7_string_describing(_ r: Recorder) {
    let x = NSRange(location: 3, length: 4)
    r.record("describing", String(describing: x))
    r.record("equals_description", String(describing: x) == x.description)
}
