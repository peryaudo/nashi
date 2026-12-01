// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_raw_value_equal_utf8(_ r: Recorder) {
    let e: String.Encoding = .utf8
    r.record("equal", e.rawValue == NSUTF8StringEncoding)
}
