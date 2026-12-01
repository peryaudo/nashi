// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_e_acute_utf16(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s = ns("\u{E9}")
    let can = s.canBeConverted(to: NSUTF16StringEncoding)
    r.record("canBeConverted", can)
    r.record("equals_data_not_nil", can == (s.data(using: NSUTF16StringEncoding) != nil))
}
